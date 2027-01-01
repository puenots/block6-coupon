#!/bin/bash
# BLOCK6 パスページを生成する。
# - 2000円ゲスト / イエロー (¥2,500→¥2,000)    : _template_discount.html → ${slug}/
# - 関係者 / ブルー (¥2,500→¥1,000)            : _template_artist.html   → ${slug}-sp/
# - フリー / ピンク (FREE・UEのみ)              : _template_free.html     → ${slug}-free/
# - ルートと events/ guide/ djs/ は公式サイト。このスクリプトでは触らない
# URLは読めるスラッグ固定（例: /ue/ と /ue-sp/）。独自ドメイン block6.djue.me で公開。
# _template_artist.html / _template_free.html は _template_discount.html から派生生成する（正本は discount 側）。
# チケットの地色は受付で渡すリストバンドの色と同じ。金額ごとの色は STILL045 の 12/26 のパスに合わせる（2027-01-02 keiju）:
# ¥2,000=イエロー/¥1,500=オレンジ/¥1,000=ブルー/FREE=ピンク/当日客=グリーン(バンドのみ)。11/28 の回の受付は 青/黄/緑/橙/桃 だった。

set -euo pipefail

cd "$(dirname "$0")"

BASE_URL="https://block6.djue.me"

# このパスを発行した回(YYYY-MM-DD)。パスの日付はこの日で固定し、翌朝6:00以降は「終了しました」表示になる。
# ⚠️ 次回(1/23〜)は URL も回ごとに分ける予定(例 /0123/ue/)。同じ URL で PASS_EVENT だけ変えると前回のリンクがまた使えてしまう。
PASS_EVENT="2026-11-28"

# GA4 測定ID。digtracks プロパティ (319283938) に相乗り。
# レポート時は hostname = block6.djue.me で絞る（page_title に DJ 名とパス種別が入る）。
GA4_ID="G-4N9ENSKWVH"

# "表示名|スラッグ"
DJS=("UE|ue" "P-KI|pki" "なおと↯まふぃあ|naoto" "FU-SE|fuse" "K.DA.B|kdab" "BAPE|bape" "TAKEDA|takeda" "yunkmr|yunkmr" "YUUKI|yuuki" "KAZUKI|kazuki" "KOUICHI|kouichi")
FREE_DJS=("UE|ue")
# ディスカウントのみ（-sp を作らない配布者）: BLOCK6 の Instagram(@block6_boogie54) / 店 Boogie54(@boogie54yokohama) 配布用
DISC_ONLY_DJS=("BLOCK6|block6" "BOOGIE54|boogie54")

# _template_artist.html を discount 版から派生させる
sed \
 -e 's|DISCOUNT PASS{{TITLE_SUFFIX}}|GUEST PASS{{TITLE_SUFFIX}}|' \
 -e 's|<div class="subtitle">Discount Pass</div>|<div class="subtitle">Guest Pass</div>|' \
 -e 's|--ticket-a: #f7d21e;|--ticket-a: #47b6f0;|' \
 -e 's|--ticket-b: #e6b900;|--ticket-b: #2391d6;|' \
 -e 's|<div class="coupon-value">¥2,000</div>|<div class="coupon-value">¥1,000</div>|' \
 -e 's|aria-label="ディスカウントパス">|aria-label="関係者パス">|' \
 -e 's|<div class="coupon-tag"></div>|<div class="coupon-tag">音楽関係者専用</div>|' \
 -e 's@BLOCK6 | DISCOUNT PASS ¥2,500 → ¥2,000@BLOCK6 | GUEST PASS ¥2,500 → ¥1,000@' \
 _template_discount.html > _template_artist.html
echo "wrote  _template_artist.html"

# _template_special.html を discount 版から派生させる(STILL045 と同じ形・11/16 keiju)
# スペシャル / オレンジ (¥2,500→¥1,500)・札なし・条件なし → ${slug}-1500/ 。¥1,000 の関係者パス(-sp)は UE だけ
sed \
 -e 's|DISCOUNT PASS{{TITLE_SUFFIX}}|SPECIAL PASS{{TITLE_SUFFIX}}|' \
 -e 's|<div class="subtitle">Discount Pass</div>|<div class="subtitle">Special Pass</div>|' \
 -e 's|--ticket-a: #f7d21e;|--ticket-a: #e07a35;|' \
 -e 's|--ticket-b: #e6b900;|--ticket-b: #c9631f;|' \
 -e 's|<div class="coupon-value">¥2,000</div>|<div class="coupon-value">¥1,500</div>|' \
 -e 's|aria-label="ディスカウントパス">|aria-label="スペシャルパス">|' \
 -e 's@BLOCK6 | DISCOUNT PASS ¥2,500 → ¥2,000@BLOCK6 | SPECIAL PASS ¥2,500 → ¥1,500@' \
 _template_discount.html > _template_special.html
echo "wrote  _template_special.html"

# _template_free.html を discount 版から派生させる
sed \
 -e 's|DISCOUNT PASS{{TITLE_SUFFIX}}|FREE PASS{{TITLE_SUFFIX}}|' \
 -e 's|<div class="subtitle">Discount Pass</div>|<div class="subtitle">Free Pass</div>|' \
 -e 's|--ticket-a: #f7d21e;|--ticket-a: #ff6ab5;|' \
 -e 's|--ticket-b: #e6b900;|--ticket-b: #ef3f90;|' \
 -e 's|<div class="coupon-value">¥2,000</div>|<div class="coupon-value">FREE</div>|' \
 -e 's|aria-label="ディスカウントパス">|aria-label="フリーパス">|' \
 -e 's|<div class="coupon-tag"></div>|<div class="coupon-tag">フリーゲスト（音楽関係者のみ）</div>|' \
 -e 's@BLOCK6 | DISCOUNT PASS ¥2,500 → ¥2,000@BLOCK6 | FREE PASS（音楽関係者のみ）@' \
 _template_discount.html > _template_free.html
echo "wrote  _template_free.html"

# 20代フリー(11/27 keiju): 配布者なし・URL 1つ(/20s/)。FREE と同じピンクのバンド(どちらも ¥0)。身分証で年齢確認
sed \
 -e 's|FREE PASS{{TITLE_SUFFIX}}|20代 FREE PASS|' \
 -e 's|<div class="subtitle">Free Pass</div>|<div class="subtitle">20代 Free Pass</div>|' \
 -e 's|aria-label="フリーパス">|aria-label="20代フリーパス">|' \
 -e 's|<div class="coupon-tag">フリーゲスト（音楽関係者のみ）</div>|<div class="coupon-tag">20代エントランスフリー</div>|' \
 -e 's|<div class="label">Invited by</div>|<div class="label">For</div>|' \
 -e 's@BLOCK6 | FREE PASS（音楽関係者のみ）@BLOCK6 | 20代 FREE PASS（20代はエントランス無料）@' \
 _template_free.html > _template_20s.html
echo "wrote  _template_20s.html"

# (dj, slug) を1行ずつ書く一時ファイル
disc_map=$(mktemp)
artist_map=$(mktemp)
free_map=$(mktemp)
special_map=$(mktemp)
trap 'rm -f "$disc_map" "$artist_map" "$free_map" "$special_map"' EXIT

# 人数注記。空文字なら .coupon-group:empty で非表示になる。
GROUP_NOTE_DISCOUNT=""
GROUP_NOTE_ARTIST="1枚で3名まで有効"
GROUP_NOTE_SPECIAL=""
GROUP_NOTE_FREE="1枚で2名まで有効"
GROUP_NOTE_20S="受付で年齢がわかる身分証をご提示ください"

# リストバンド注記（チケット地色と同じ色のバンドを受付で渡す）。空文字なら .coupon-band:empty で非表示。
BAND_NOTE_DISCOUNT="受付でイエローのリストバンドをお渡しします"
BAND_NOTE_ARTIST="受付でブルーのリストバンドをお渡しします"
BAND_NOTE_SPECIAL="受付でオレンジのリストバンドをお渡しします"
BAND_NOTE_FREE="受付でピンクのリストバンドをお渡しします"

# ルート(index.html)・events/・guide/・djs/ は公式サイト(2027-01-01〜)。ここでは作らない。
# 作り直すときは手元の block6-site/site/build_site.py → dist/ の中身をこのフォルダに上書きする。パスの各フォルダ・logo*.png・ogp.jpg・og/ のパス用画像は消さない。


generate() {
  local dj="$1"
  local dir="$2"
  local template="$3"
  local map_file="$4"
  local group_note="$5"
  local band_note="$6"

  printf '%s\t%s\n' "$dj" "$dir" >> "$map_file"

  # 表示名が長い（6文字超）ときはチケット内で縮小するクラスを付ける
  local name_class=""
  if [ "${#dj}" -gt 6 ]; then name_class=" long"; fi

  # フォルダの深さに合わせてロゴの場所を変える(/ue/ → ../ 、/0123/ue/ → ../../)
  local up="../" d="$dir"
  while [[ "$d" == */* ]]; do up="../$up"; d="${d#*/}"; done

  mkdir -p "$dir"
  sed -e "s|{{DJ_NAME}}|${dj}|g" \
      -e "s|{{NAME_CLASS}}|${name_class}|g" \
      -e "s|{{TITLE_SUFFIX}}| (${dj})|g" \
      -e "s|{{GA4_ID}}|${GA4_ID}|g" \
      -e "s|{{BASE_URL}}|${BASE_URL}|g" \
      -e "s|{{OG_IMAGE}}|${BASE_URL}/og/${dir}.jpg|g" \
      -e "s|{{LOGO_SRC}}|${up}logo_glow.png|g" \
      -e "s|{{GROUP_NOTE}}|${group_note}|g" \
      -e "s|{{PASS_EVENT}}|${PASS_EVENT}|g" \
      -e "s|{{BAND_NOTE}}|${band_note}|g" \
      -e '/{{LINKS}}/d' \
      "$template" > "${dir}/index.html"
  echo "wrote  ${dir}/index.html"
}

for entry in "${DJS[@]}"; do
  dj="${entry%%|*}"
  slug="${entry##*|}"
  generate "$dj" "$slug" "_template_discount.html" "$disc_map" "$GROUP_NOTE_DISCOUNT" "$BAND_NOTE_DISCOUNT"
  generate "$dj" "${slug}-1500" "_template_special.html" "$special_map" "$GROUP_NOTE_SPECIAL" "$BAND_NOTE_SPECIAL"
  if [ "$slug" = "ue" ]; then
    generate "$dj" "${slug}-sp" "_template_artist.html" "$artist_map" "$GROUP_NOTE_ARTIST" "$BAND_NOTE_ARTIST"
  fi
done

for entry in "${DISC_ONLY_DJS[@]}"; do
  dj="${entry%%|*}"
  slug="${entry##*|}"
  generate "$dj" "$slug" "_template_discount.html" "$disc_map" "$GROUP_NOTE_DISCOUNT" "$BAND_NOTE_DISCOUNT"
done

for entry in "${FREE_DJS[@]}"; do
  dj="${entry%%|*}"
  slug="${entry##*|}"
  generate "$dj" "${slug}-free" "_template_free.html" "$free_map" "$GROUP_NOTE_FREE" "$BAND_NOTE_FREE"
done

# 20代フリー(配布者なし・1ページ)
twenties_map=$(mktemp)
trap 'rm -f "$disc_map" "$artist_map" "$free_map" "$special_map" "$twenties_map"' EXIT
generate "20代" "20s" "_template_20s.html" "$twenties_map" "$GROUP_NOTE_20S" "$BAND_NOTE_FREE"

# ── 1/23(2027)の回 ── URL は回ごとに分ける(/0123/…)。11/28 のパスとひな形を混ぜない。
# /0123/ = 公式サイトに来た人に渡す ¥2,000 パス。/0123/ue/ など = DJ が自分のお客さんに配る ¥2,000 パス(どちらも 2027-01-01 keiju)。
DJS_0123=("UE|ue" "P-KI|pki" "なおと↯まふぃあ|naoto" "FU-SE|fuse" "BAPE|bape" "DJ 8MAN|8man")
PASS_EVENT="2027-01-23"
# 11/28 のひな形から 1/23 のひな形を作る(元 → 先)
to_0123() {
 sed \
  -e 's|11/28 (SAT)|1/23 (SAT)|g' \
  -e 's|{{OG_IMAGE}}|{{OG_IMAGE}}?v=2|' \
  -e 's|2026 / <span class="accent">11 / 28</span> (SAT)|2027 / <span class="accent">1 / 23</span> (SAT)|' \
  -e 's|<span id="ticket-date">2026.9.26 (SAT)</span>|<span id="ticket-date">2027.1.23 (SAT)</span>|' \
  -e 's|<div class="lineup-names">K.DA.B</div>|<div class="lineup-names">DJ 8MAN</div>|' \
  -e 's|<small>次回のパスは DJ からお受け取りください</small>|<small>次回の案内は <a href="/" style="color:inherit">block6.djue.me</a> へ</small>|' \
  "$1" > "$2"
}
to_0123 _template_discount.html _template_0123.html
to_0123 _template_special.html _template_0123_1500.html
to_0123 _template_artist.html _template_0123_sp.html
to_0123 _template_free.html _template_0123_free.html
map_0123=$(mktemp); map_0123_1500=$(mktemp); map_0123_sp=$(mktemp); map_0123_free=$(mktemp)
trap 'rm -f "$disc_map" "$artist_map" "$free_map" "$special_map" "$twenties_map" "$map_0123" "$map_0123_1500" "$map_0123_sp" "$map_0123_free"' EXIT
generate "BLOCK6" "0123" "_template_0123.html" "$map_0123" "$GROUP_NOTE_DISCOUNT" "$BAND_NOTE_DISCOUNT"
for entry in "${DJS_0123[@]}"; do
  generate "${entry%%|*}" "0123/${entry##*|}" "_template_0123.html" "$map_0123" "$GROUP_NOTE_DISCOUNT" "$BAND_NOTE_DISCOUNT"
  generate "${entry%%|*}" "0123/${entry##*|}-1500" "_template_0123_1500.html" "$map_0123_1500" "$GROUP_NOTE_SPECIAL" "$BAND_NOTE_SPECIAL"
done
# ¥1,000 と FREE は UE だけ(2027-01-02 keiju)
generate "UE" "0123/ue-sp" "_template_0123_sp.html" "$map_0123_sp" "$GROUP_NOTE_ARTIST" "$BAND_NOTE_ARTIST"
generate "UE" "0123/ue-free" "_template_0123_free.html" "$map_0123_free" "$GROUP_NOTE_FREE" "$BAND_NOTE_FREE"

{
  echo "# BLOCK6 — パスURL一覧"
  echo
  echo "11/28 (SAT) @ Boogie54 Yokohama。配布者別のパスURL。ルートは公式サイト。"
  echo "チケットの地色は受付で渡すリストバンドの色と同じ（STILL045 と同じ色。当日客=グリーンはバンドのみ）。"
  echo
  echo "## URL一覧(1/23・2027)"
  echo
  echo "**2000円（イエロー・¥2,500 → ¥2,000）。BLOCK6 は公式サイトに来た人に渡す分:**"
  echo
  echo "| 配布者 | URL |"
  echo "|----|-----|"
  while IFS=$'\t' read -r dj dir; do
    echo "| ${dj} | ${BASE_URL}/${dir}/ |"
  done < "$map_0123"
  echo
  echo "**スペシャル（オレンジ・¥2,500 → ¥1,500・個別に渡す用）:**"
  echo
  echo "| 配布者 | URL |"
  echo "|----|-----|"
  while IFS=$'\t' read -r dj dir; do
    echo "| ${dj} | ${BASE_URL}/${dir}/ |"
  done < "$map_0123_1500"
  echo
  echo "**関係者（ブルー・¥2,500 → ¥1,000・1枚で3名まで・UE のみ）:**"
  echo
  echo "| 配布者 | URL |"
  echo "|----|-----|"
  while IFS=$'\t' read -r dj dir; do
    echo "| ${dj} | ${BASE_URL}/${dir}/ |"
  done < "$map_0123_sp"
  echo
  echo "**フリー（ピンク・FREE・音楽関係者のみ・1枚で2名まで）:**"
  echo
  echo "| 配布者 | URL |"
  echo "|----|-----|"
  while IFS=$'\t' read -r dj dir; do
    echo "| ${dj} | ${BASE_URL}/${dir}/ |"
  done < "$map_0123_free"
  echo
  echo "## URL一覧(11/28・終了)"
  echo
  echo "**公式サイト（IG bio の飛び先）:** ${BASE_URL}/"
  echo
  echo "**2000円ゲスト（イエロー・¥2,500 → ¥2,000）:**"
  echo
  echo "| 配布者 | URL |"
  echo "|----|-----|"
  while IFS=$'\t' read -r dj dir; do
    echo "| ${dj} | ${BASE_URL}/${dir}/ |"
  done < "$disc_map"
  echo
  echo "**スペシャル（オレンジ・¥2,500 → ¥1,500・個別に渡す用）:**"
  echo
  echo "| 配布者 | URL |"
  echo "|----|-----|"
  while IFS=$'\t' read -r dj dir; do
    echo "| ${dj} | ${BASE_URL}/${dir}/ |"
  done < "$special_map"
  echo
  echo "**関係者（ブルー・¥2,500 → ¥1,000・1枚で3名まで・UE のみ）:**"
  echo
  echo "| 配布者 | URL |"
  echo "|----|-----|"
  while IFS=$'\t' read -r dj dir; do
    echo "| ${dj} | ${BASE_URL}/${dir}/ |"
  done < "$artist_map"
  echo
  echo "**フリー（ピンク・FREE・音楽関係者のみ・1枚で2名まで）:**"
  echo
  echo "| 配布者 | URL |"
  echo "|----|-----|"
  while IFS=$'\t' read -r dj dir; do
    echo "| ${dj} | ${BASE_URL}/${dir}/ |"
  done < "$free_map"
  echo
  echo "**20代フリー（ピンク・FREE・配布者なし・身分証で年齢確認）:** ${BASE_URL}/20s/"
  echo
  echo "## ビルド"
  echo
  echo '```bash'
  echo "./build.sh"
  echo '```'
  echo
  echo "独自ドメイン: block6.djue.me（GoDaddy DNS で CNAME block6 → puenots.github.io）。"
  echo "GA4 測定IDは build.sh 冒頭の GA4_ID。"
} > README.md

echo "wrote  README.md"
