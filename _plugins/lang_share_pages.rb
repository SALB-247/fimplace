# frozen_string_literal: true
#
# 외국어 공유용 주소. 화면 번역은 브라우저에서 하지만 SNS 미리보기 로봇은 스크립트를 돌리지 않아
# '?lang=en' 주소를 공유해도 한국어 카드가 나온다. 그래서 카드 정보만 그 언어로 담은 이동 페이지를 따로 둔다.
#   /en/ · /ja/ · /<언어>/map/ · /<언어>/planner/ · /<언어>/search/   → 그 화면을 해당 언어로
#   /s/<shortid>/<언어>/                                              → 노트를 해당 언어로 (share_buttons.html 이 공유)
require 'cgi'

module LangSharePages
  PAGES = {
    '' => { 'en' => ['Fimplace | LE SSERAFIM place archive', 'Cafes, restaurants, filming locations and concert venues connected to LE SSERAFIM, on one map. Browse by country, city or member.'],
            'ja' => ['Fimplace | LE SSERAFIM ゆかりの場所アーカイブ', 'LE SSERAFIM ゆかりのカフェ・飲食店・撮影地・公演会場をひとつの地図に。国・地域・メンバー別に探せます。'] },
    'map/' => { 'en' => ['Fimplace Map', 'Every LE SSERAFIM-related place on one map.'],
                'ja' => ['Fimplace マップ', 'LE SSERAFIM ゆかりの場所をひとつの地図で。'] },
    'planner/' => { 'en' => ['Plan a route | Fimplace', 'Pick LE SSERAFIM spots, put them in order and open directions.'],
                    'ja' => ['ルート作成 | Fimplace', 'LE SSERAFIM ゆかりの場所を選んで、並べ替えて、経路案内まで。'] },
    'search/' => { 'en' => ['Search places | Fimplace', 'Search LE SSERAFIM spots by name, address, tag or member.'],
                   'ja' => ['場所を検索 | Fimplace', 'LE SSERAFIM ゆかりの場所を名前・住所・タグ・メンバーで検索。'] }
  }.freeze
  LOCALE = { 'en' => 'en_US', 'ja' => 'ja_JP' }.freeze

  module_function

  def html(site, lang, dir, target, title, desc, image, size)
    root = "#{site.config['url'].to_s.chomp('/')}#{site.baseurl}"
    e = ->(s) { CGI.escapeHTML(s.to_s) }
    img = image =~ %r{\Ahttps?://} ? image : "#{root}/#{image.sub(%r{\A/}, '')}"
    <<~HTML
      <!DOCTYPE html>
      <html lang="#{lang}"><head>
      <meta charset="UTF-8">
      <title>#{e.(title)}</title>
      <link rel="canonical" href="#{e.(root + target)}">
      <link rel="alternate" hreflang="ko" href="#{e.(root + target)}">
      <meta name="robots" content="noindex, follow">
      <meta name="description" content="#{e.(desc)}">
      <meta property="og:site_name" content="#{e.(site.config['title'])}">
      <meta property="og:locale" content="#{LOCALE[lang]}">
      <meta property="og:type" content="website">
      <meta property="og:url" content="#{e.("#{root}/#{dir}")}">
      <meta property="og:title" content="#{e.(title)}">
      <meta property="og:description" content="#{e.(desc)}">
      <meta property="og:image" content="#{e.(img.gsub(' ', '%20'))}">
      <meta property="og:image:width" content="#{size[0]}">
      <meta property="og:image:height" content="#{size[1]}">
      <meta name="twitter:card" content="summary_large_image">
      <meta name="twitter:title" content="#{e.(title)}">
      <meta name="twitter:description" content="#{e.(desc)}">
      <meta name="twitter:image" content="#{e.(img.gsub(' ', '%20'))}">
      <script>(function(){var q=new URLSearchParams(location.search);q.set('lang','#{lang}');location.replace(#{(site.baseurl.to_s + target).to_json}+'?'+q+location.hash);})();</script>
      <noscript><meta http-equiv="refresh" content="0; url=#{e.("#{site.baseurl}#{target}?lang=#{lang}")}"></noscript>
      </head><body><p><a href="#{e.("#{site.baseurl}#{target}?lang=#{lang}")}">#{e.(title)}</a></p></body></html>
    HTML
  end

  def add(site, lang, dir, *args)
    page = Jekyll::PageWithoutAFile.new(site, site.source, dir.chomp('/'), 'index.html')
    page.content = html(site, lang, dir, *args)
    page.data['layout'] = nil
    page.data['sitemap'] = false
    page.data['render_with_liquid'] = false
    site.pages << page
  end

  def generate(site)
    image = site.config['default_og_image'] || '/assets/image.jpg'
    dims = site.data['og_default_size'] || {}
    size = [dims['w'] || 1200, dims['h'] || 630]
    PAGES.each do |path, langs|
      langs.each { |lang, (title, desc)| add(site, lang, "#{lang}/#{path}", "/#{path}", title, desc, image, size) }
    end

    seen = {}
    site.collections['notes'].docs.each do |note|
      sid = note.data['shortid'].to_s.strip
      next if sid.empty? || seen[sid]
      seen[sid] = true
      src, dim = OgImage.og_variant(site, note.data['image'] || Shortlinks.pick_image(note.content) || image)
      title = note.data['title_en'] || note.data['title']
      desc  = note.data['summary_en'].to_s
      desc  = note.data['intro_en'].to_s if desc.empty?
      add(site, 'en', "s/#{sid}/en/", note.data['en_url'] || note.url, title, desc, src, dim || size)
      add(site, 'ja', "s/#{sid}/ja/", note.url, note.data['title_ja'] || title, note.data['summary_ja'] || desc, src, dim || size)
    end
  end
end

# 요약(note_summary_en)·대표 이미지(og_image_generator)가 다 채워진 뒤
Jekyll::Hooks.register(:site, :pre_render, priority: :low) { |site| LangSharePages.generate(site) }
