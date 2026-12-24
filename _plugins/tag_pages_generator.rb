# frozen_string_literal: true
#
# 태그 / 멤버 별 인덱스 페이지 자동 생성
#
#   /tag/{tagname}/      - 해당 태그가 달린 노트 목록
#   /member/{member}/    - 해당 멤버가 등장하는 노트 목록
#
# 각 페이지는 _layouts/term_index.html 을 사용

module TermPages
  # 목록에 보일 날짜 = 방문·게시일 중 최신 (event_period_generator 의 visit_dates, 없으면 이벤트 시작일).
  # 멤버 페이지는 그 멤버 이름이 적힌 기록을 먼저 쓴다 — 여러 멤버가 다른 날 간 곳에서 남의 날짜가 나오지 않게.
  def self.day(note, member = nil)
    visits = Array(note.data['visit_dates']).select { |v| v['date'] }
    if member
      names = MemberExtractor::MEMBERS
      mine  = visits.select { |v| names.fetch(member, [member]).any? { |a| v['label'].to_s.downcase.include?(a) } }
      mine  = visits.reject { |v| names.values.flatten.any? { |a| v['label'].to_s.downcase.include?(a) } } if mine.empty?
      visits = mine unless mine.empty?
    end
    d = visits.map { |v| v['date'] }.max || note.data['event_start']
    d && d.strftime('%Y-%m-%d')
  end

  # 지역 필터용: 노트 URL → 나라(묶음)·지역. 지도의 국가·지역 셀렉터와 같은 기준
  def self.place_table(site)
    groups    = site.data['country_groups'] || {}
    cats      = site.data['tag_categories'] || {}
    countries = Array(cats['국가 (라벨)'])
    overseas  = Array(cats['해외 (지역)'])
    places    = Array(site.data['places'])
    flag  = ->(c) { c.upcase.each_char.map { |ch| 0x1F1E6 + ch.ord - 65 }.pack('U*') }
    names = places.group_by { |p| p['country'] }.to_h do |c, ps|
      tag = ps.flat_map { |p| p['tags'] & countries }.tally.max_by { |_, n| n }&.first
      [c, c == 'kr' ? '한국' : (tag || c.upcase)]
    end
    places.to_h do |p|
      c = p['country']
      gid, g = groups.find { |_, v| v['members'].include?(c) }
      region = g && g['region'] == 'country' ? names[c] : (p['region'] || (p['tags'] & overseas).first)
      [p['url'].delete_prefix(site.baseurl.to_s),
       { 'country' => gid || c, 'country_label' => g ? g['label'] : "#{flag.(c)} #{names[c]}", 'region' => region }]
    end
  end

  class TermPage < Jekyll::Page
    def initialize(site, base, kind, term, notes)
      @site = site
      @base = base
      @dir  = "#{kind}/#{term}"
      @name = 'index.html'

      days = notes.to_h { |n| [n.url, TermPages.day(n, kind == 'member' ? term : nil)] }

      self.process(@name)
      self.data = {
        'layout' => 'term_index',
        'title'  => kind == 'member' ? "#{term} 관련 장소" : "##{term}",
        'kind'   => kind,
        'term'   => term,
        'days'   => days,
        'notes'  => notes.sort_by { |n| [days[n.url].to_s, n.data['last_modified_at_timestamp'].to_s] }.reverse
      }
    end
  end

  class Generator < Jekyll::Generator
    safe true
    priority :low

    def generate(site)
      notes = site.collections['notes'].docs

      # 태그 인덱스
      tags = Hash.new { |h, k| h[k] = [] }
      notes.each do |n|
        Array(n.data['tags']).each { |t| tags[t.to_s] << n }
      end
      tags.each do |term, ns|
        site.pages << TermPage.new(site, site.source, 'tag', term, ns)
      end

      # 멤버 인덱스
      members = Hash.new { |h, k| h[k] = [] }
      notes.each do |n|
        Array(n.data['members']).each { |m| members[m.to_s] << n }
      end
      members.each do |term, ns|
        site.pages << TermPage.new(site, site.source, 'member', term, ns)
      end

      # site 변수에 노출 (목록 페이지에서 사용)
      site.data['all_tags']    = tags.map    { |t, ns| { 'name' => t, 'count' => ns.size } }.sort_by { |x| -x['count'] }
      site.data['all_members'] = members.map { |m, ns| { 'name' => m, 'count' => ns.size } }.sort_by { |x| -x['count'] }
    end
  end
end

# places_generator 도 같은 우선순위(:low)라 생성 단계가 다 끝난 뒤에 붙인다
Jekyll::Hooks.register :site, :pre_render do |site|
  site.data['term_places'] = TermPages.place_table(site)
end
