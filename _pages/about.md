---
layout: page
title: 소개
description: 핌플레이스가 무엇이고 어떻게 쓰는지 — 장소 찾기부터 코스 짜기까지 사용법 안내.
permalink: /about
---

## <span data-i18n="about_title">핌플레이스 (Fimplace)</span>

<span data-i18n="about_intro">핌플레이스는 르세라핌 관련 장소를 기록하는 보관소입니다.
자체 컨텐츠 촬영지, SNS에 등장한 장소, 콘서트장, 멤버들이 다녀간 카페 등 르세라핌과 연관된 모든 장소를 기록합니다.</span>

<span data-i18n="about_contact">문의: **fim.hlight@gmail.com**</span>

---

<h2 id="guide" data-i18n="about_howto">사이트 사용법</h2>

<style>
  .fim-guide { margin:0.8em 0 1.6em; }
  .fim-step { padding:1em 0; border-bottom:1px solid var(--border); }
  .fim-step:last-child { border-bottom:0; }
  .fim-step h3 { margin:0 0 0.4em; font-size:1.1em; }
  .fim-step ul { margin:0; padding-left:1.2em; }
  .fim-step li { margin:0.3em 0; line-height:1.6; }
  .fim-step-go { display:flex; flex-wrap:wrap; gap:0.5em; margin:0.7em 0 0; }
  .fim-step-go a { padding:0.45em 1em; border:1px solid var(--border); border-radius:999px; background:var(--box-bg); color:var(--text); font-size:0.9em; text-decoration:none; }
  .fim-step-go a:hover { background:var(--link-hover); border-color:var(--primary); }
  .fim-step-go a::after { content:none !important; }
</style>
<div class="fim-guide">
<section class="fim-step">
<h3 id="guide-find"><span data-i18n="guide_find">장소 찾기</span></h3>
<ul>
<li data-i18n="guide_find_map">지도에서 나라·지역·종류·멤버·기간으로 골라 볼 수 있습니다. 지도의 위치 버튼을 누르면 내 주변이 보입니다.</li>
<li data-i18n="guide_find_search">검색창에는 ‘윤진 LA 카페’처럼 멤버·지역·종류를 띄어 써 보세요. 줄임말로도 찾을 수 있습니다.</li>
<li data-i18n="guide_find_ended">문을 닫았거나 끝난 곳은 지도에서 숨겨 둡니다. ‘종료·폐업 장소도 표시’를 켜면 함께 보입니다.</li>
</ul>
<p class="fim-step-go">
<a class="internal-link" href="{{ site.baseurl }}/map/" data-i18n="guide_open_map">지도 열기</a>
<a class="internal-link" href="{{ site.baseurl }}/search/" data-i18n="guide_open_search">검색하기</a>
</p>
</section>
<section class="fim-step">
<h3 id="guide-place"><span data-i18n="guide_place">장소 살펴보기</span></h3>
<ul>
<li data-i18n="guide_place_photo">장소 페이지에서 사진을 누르면 크게 볼 수 있습니다.</li>
<li data-i18n="guide_place_addr">‘주소 복사’를 누르거나 지도 링크를 눌러 지도 앱에서 엽니다.</li>
<li data-i18n="guide_place_near">‘근처 장소’에서 함께 들를 만한 곳을 가까운 순서로 볼 수 있습니다.</li>
</ul>
</section>
<section class="fim-step">
<h3 id="guide-route"><span data-i18n="guide_route">코스 짜기</span></h3>
<ul>
<li data-i18n="guide_route_add">지도나 장소 페이지에서 ‘코스에 담기’를 누릅니다.</li>
<li data-i18n="guide_route_sort">코스 화면에서 끌어서 순서를 바꾸거나 ‘가까운 순서로 정리’를 누릅니다.</li>
<li data-i18n="guide_route_go">한국은 카카오맵·네이버지도, 해외는 구글맵 길찾기로 이어집니다. 코스를 링크로 보낼 수도 있습니다.</li>
</ul>
<p class="fim-step-go">
<a class="internal-link" href="{{ site.baseurl }}/planner/" data-i18n="guide_open_plan">코스 짜러 가기</a>
</p>
</section>
<section class="fim-step">
<h3 id="guide-browse"><span data-i18n="guide_browse">모아 보기</span></h3>
<ul>
<li data-i18n="guide_browse_member">홈의 멤버 버튼이나 태그 페이지에서 멤버별·종류별로 모아 볼 수 있습니다.</li>
<li data-i18n="guide_browse_hubs">위쪽 ‘모음’ 메뉴에 촬영지, 공연 무대, 투어 일정을 정리해 두었습니다.</li>
<li data-i18n="guide_browse_fresh">새로 올라온 곳은 홈 아래쪽 ‘새로 추가된 장소’에 나옵니다.</li>
</ul>
<p class="fim-step-go">
<a class="internal-link" href="{{ site.baseurl }}/tags/" data-i18n="guide_open_tags">태그 보기</a>
</p>
</section>
<section class="fim-step">
<h3 id="guide-tips"><span data-i18n="guide_tips">알아두면 좋은 것</span></h3>
<ul>
<li data-i18n="guide_tips_lang">위쪽 🌐 버튼으로 한국어·영어·일본어를 바꿀 수 있습니다.</li>
<li data-i18n="guide_tips_home">휴대폰 브라우저 메뉴에서 ‘홈 화면에 추가’를 고르면 앱처럼 열 수 있습니다.</li>
<li data-i18n="guide_tips_report">문을 닫았거나 틀린 정보를 발견하면 장소 페이지의 ‘폐업·정보 오류 제보’로 알려 주세요.</li>
</ul>
</section>
</div>

---

<span data-i18n="about_credit_flags">국기 그림:</span> [Twemoji](https://github.com/twitter/twemoji) (CC-BY 4.0) · [Twemoji Country Flags](https://github.com/talkjs/country-flag-emoji-polyfill)
