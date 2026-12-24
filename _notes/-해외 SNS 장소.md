---
title: 해외 SNS 장소
shortid: hal9k
title_en: "Overseas SNS Places"
intro_en: "Places outside Korea that appeared on the members' SNS — Weverse posts, DMs and Instagram."
hide_backlinks: true
---
SNS(위버스·DM·인스타 등)에 올라온 해외 장소 모음. 국내 장소는 [[SNS 장소]]에 있다.
{: .hub-intro}

## 목록

<!-- 아래 표는 노트 데이터에서 자동 생성된다. 해외 SNS 노트를 만들면 자동으로 나타나므로 수동 추가가 필요 없다. -->

{%- assign SNS_TAGS = "인스타,위버스,DM,멤트,틱톡,공트,위버스라이브" | split: "," -%}
{%- assign COUNTRIES = site.data.tag_categories["국가 (라벨)"] -%}
{%- assign overseas = site.data.places | where_exp: "p", "p.country != 'kr'" | sort: "date" | reverse -%}
<table class="overseas-sns">
<thead><tr><th>Place</th><th>위치</th><th>날짜</th><th>멤버</th><th>SNS</th></tr></thead>
<tbody>
{%- for p in overseas -%}
{%- assign is_sns = false -%}
{%- assign sns_list = "" -%}
{%- for t in p.tags -%}
{%- if SNS_TAGS contains t -%}
{%- assign is_sns = true -%}
{%- if sns_list == "" -%}{%- assign sns_list = t -%}{%- else -%}{%- assign sns_list = sns_list | append: ", " | append: t -%}{%- endif -%}
{%- endif -%}
{%- endfor -%}
{%- if is_sns -%}
{%- assign cname = "" -%}
{%- for t in p.tags -%}{%- if COUNTRIES contains t -%}{%- assign cname = t -%}{%- endif -%}{%- endfor -%}
<tr data-group="{{ cname }}" data-flag="{{ p.country | country_flag }}"><td><a class="internal-link" href="{{ p.url }}">{{ p.title }}</a></td><td>{{ p.country | country_flag }} {{ cname }}{% if p.region %} {{ p.region }}{% endif %}</td><td>{{ p.date }}</td><td>{{ p.members | join: ", " }}</td><td>{{ sns_list }}</td></tr>
{%- endif -%}
{%- endfor -%}
</tbody>
</table>
