# frozen_string_literal: true
#
# 검색 인덱스 생성 (Ruby 플러그인)
# Liquid 템플릿보다 안정적, 본문에서 iframe/이미지/마크다운 노이즈 제거

module SearchIndexer
  class Generator < Jekyll::Generator
    safe true
    priority :low

    def generate(site)
      via = hub_rows(site)
      items = site.collections['notes'].docs.filter_map do |note|
        title = note.data['title'].to_s.strip
        next nil if title.empty?
        # 대표 날짜: 방문기록(최신) → 이벤트 시작일 (event_period_generator 주입값)
        vdates = Array(note.data['visit_dates']).map { |v| v['date'] }.compact
        rep_date = (vdates.max) || note.data['event_start']
        {
          'title'   => title,
          'url'     => "#{site.baseurl}#{note.url}",
          'tags'    => Array(note.data['tags']).map(&:to_s),
          'members' => Array(note.data['members']).map(&:to_s),
          'address' => extract_address_line(note.content.to_s),
          'name_en' => note.data['name_en'].to_s, 'address_en' => note.data['address_en'].to_s,   # places_en.rb
          'name_ja' => note.data['name_ja'].to_s,                                                   # places_en.rb (일본어 이름)
          # 구글 카테고리 — 'convenience store'·'飲食店' 처럼 업종으로 찾는 사람이 많다
          'cat' => [note.data['category_en'], note.data['category_ja']].compact.map(&:to_s).reject(&:empty?),
          'date'    => (rep_date ? rep_date.strftime('%Y-%m-%d') : nil),
          # 영상·회차 제목 — 모음 표에서 이 노트 행의 다른 칸('🔥르세라핌vs강나미 …'). 본문 메모 줄이 없는 노트도 제목으로 찾히게 (2026-12-24)
          'via'     => (via[title] || []).uniq.join(' / ')[0, 400],
          'excerpt' => clean_excerpt(note.content.to_s, 500)
        }
      end
      site.data['search_index'] = items
    end

    private

    # 모음(허브) 노트 원본의 표 행 `| [[장소]] | … | … |` → { '장소' => ['우상단 …'] }.
    # 이 시점의 note.content 는 위키링크가 HTML 로 바뀐 뒤라 파일을 다시 읽는다
    def hub_rows(site)
      out = Hash.new { |h, k| h[k] = [] }
      site.collections['notes'].docs.each do |hub|
        next unless hub.data['hide_backlinks']
        raw = File.read(hub.path, encoding: 'utf-8') rescue next
        raw.each_line do |line|
          next unless line.start_with?('|')
          cells = line.strip.sub(/\A\|/, '').sub(/\|\z/, '').split(/(?<!\\)\|/).map(&:strip)
          m = cells.first.to_s.match(/\[\[([^\]|]+)(?:\|[^\]]*)?\]\]/)
          next unless m
          text = cells[1..].map { |c| clean_excerpt(c, 200) }.reject(&:empty?).join(' ')
          out[m[1].strip] << text unless text.empty?
        end
      end
      out
    end

    def clean_excerpt(content, limit)
      t = content.dup
      t.gsub!(/<iframe[\s\S]*?<\/iframe>/i, '')
      t.gsub!(/<blockquote[\s\S]*?<\/blockquote>/i, '')
      t.gsub!(/<script[\s\S]*?<\/script>/i, '')
      t.gsub!(/<[^>]+>/, ' ')
      t.gsub!(/!\[[^\]]*\]\([^)]+\)/, ' ')
      t.gsub!(/\[\[([^\]|]+)(?:\|[^\]]+)?\]\]/, '\1 ')
      t.gsub!(/\[([^\]]+)\]\([^)]+\)/, '\1 ')
      t.gsub!('\|', '|')                     # 표 오인 방지 이스케이프(\|)는 검색 본문에서 뺀다
      t.gsub!(/[#*_`>~-]/, ' ')
      t.gsub!(/\s+/, ' ')
      t.strip!
      t.length > limit ? t[0...limit] : t
    end

    KR_REGION = %w[서울 부산 대구 인천 광주 대전 울산 세종 경기 강원 충북 충남 전북 전남 경북 경남 제주]
    # ⚠️ 공백을 \s+ 로 두면 개행까지 먹어 다음 줄(허브 노트의 표)을 통째로 빨아들인다 → [ \t]+ 로 못박는다
    ADDR_REGEX = /(?:#{KR_REGION.join('|')})(?:특별시|광역시|특별자치도|도)?[ \t]+\S[^\n]*/

    # 이 시점의 content 는 bidirectional_links 가 [[위키링크]] 를 <a class='internal-link'> 로
    # 바꾼 뒤라 HTML 이 섞여 있다. 태그를 떼고 공백을 눌러서 돌려준다.
    def clean_addr(s)
      s.to_s.gsub(/<[^>]+>/, ' ').gsub(/\s+/, ' ').strip
    end

    def extract_address_line(content)
      # 1) ## 위치 / ## 주소 헤딩 다음 줄
      m = content.match(/##\s*(?:위치|주소|주\s*소|위\s*치|location|address)\s*\n+([^\n#]+)/i)
      return clean_addr(m[1]) if m

      # 2) 본문에서 한국 도/시 prefix 패턴 첫 라인
      m = content.match(ADDR_REGEX)
      return clean_addr(m[0]) if m

      ''
    end
  end
end

# 검색 필터용 나라·지역 — 지도와 같은 기준(TermPages.place_table). places 가 생성 단계 끝에 생기므로 렌더 직전에 붙인다
Jekyll::Hooks.register :site, :pre_render do |site|
  table = TermPages.place_table(site)
  Array(site.data['search_index']).each do |it|
    pl = table[it['url'].delete_prefix(site.baseurl.to_s)] or next
    it['c'] = pl['country']
    it['cl'] = pl['country_label']
    it['r'] = pl['region']
  end
end
