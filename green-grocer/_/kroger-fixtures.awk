# Embed only the synthetic HTTP bodies selected in stage-storefront-sources.
BEGIN { print "module KrogerFixtures" }
FNR == 1 {
    if (NR > 1) print "\""
    name = FILENAME
    sub(/^.*\//, "", name)
    sub(/\.json$/, "", name)
    gsub(/-/, "_", name)
    printf "\nexport\nsample_%s : Text\nsample_%s = \"", name, name
}
{
    # Escape the fixture as a source string. Keep whitespace between JSON tokens.
    gsub(/\\/, "\\\\\\\\")
    gsub(/"/, "\\\"")
    printf "%s ", $0
}
END { print "\"" }
