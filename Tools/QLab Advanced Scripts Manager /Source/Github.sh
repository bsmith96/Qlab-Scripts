# Public GitHub API for discovery. codeload preserves heads/tags disambiguation.
github_refs() (
 set -euo pipefail
 local file kind page count prefix
 file=$(mktemp "$state/refs.XXXXXX")
 trap 'rm -f "$file" "$file.names"' EXIT
 for kind in branches tags; do
  page=1
  while :; do
   fetch_https "https://api.github.com/repos/$repo/$kind?per_page=100&page=$page" "$file" || die "GitHub could not list $kind. Check public access and API rate limits."
   prefix=refs/tags/
   if [[ "$kind" == branches ]]; then prefix=refs/heads/; fi
   /usr/bin/perl -MJSON::PP -0777 -ne '
    my $rows = decode_json($_); die unless ref($rows) eq "ARRAY";
    binmode STDOUT, ":utf8";
    for (@$rows) { die unless defined $_->{name} && $_->{name} !~ /[[:cntrl:]]/; print $_->{name},"\n" }
   ' "$file" > "$file.names" || die "Invalid GitHub $kind response."
   sed "s|^|$prefix|" "$file.names"
   count=$(wc -l < "$file.names")
   [[ "$count" -eq 100 ]] || break
   page=$((page+1))
  done
 done
)
github_snapshot(){
 local encoded archive="$tmp/repository.zip"
 [[ "$ref" != *..* && "$ref" != /* && "$ref" != *//* && "$ref" != */ && "$ref" != *[[:cntrl:]]* ]] || die "Invalid Git reference."
 encoded=$(printf %s "$ref" | /usr/bin/perl -pe 's/([^a-zA-Z0-9_.~\/-])/sprintf("%%%02X",ord $1)/ge')
 fetch_https "https://codeload.github.com/$repo/zip/$encoded" "$archive" || die "Cannot download $ref. Check public GitHub access and the branch or tag."
 revision=$(unzip -z "$archive" | tail -1)
 [[ "$revision" =~ ^[0-9a-f]{40}$ ]] || die "Missing commit ID in GitHub archive."
 mkdir "$tmp/repo"
 /usr/bin/tar -xf "$archive" -C "$tmp/repo" --strip-components 1
 rm -f "$archive"
 src="$tmp/repo/Scripts"
}
