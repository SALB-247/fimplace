# 국가 코드(ISO 3166-1 alpha-2, 노트 frontmatter country:) → 국기 이모지. {{ p.country | country_flag }} → 🇵🇭
module CountryFlagFilter
  def country_flag(code)
    c = code.to_s.strip.upcase
    return '' unless c =~ /\A[A-Z]{2}\z/
    c.each_char.map { |ch| 0x1F1E6 + ch.ord - 65 }.pack('U*')
  end
end

Liquid::Template.register_filter(CountryFlagFilter)
