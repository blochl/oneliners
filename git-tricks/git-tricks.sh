# Nicely formatted overview of the entire tree:
git log --graph --oneline --decorate --all

# Show the list of changed files:
git <diff ... or show ...> | sed -n 's|^+++ ./||p'

# Show the list of newly added files:
git <diff ... or show ...> | sed -n '/^--- \/dev\/null/{n;s|^+++ ./||p;}'

# Show the list of changed files only (excluding the newly added ones):
git <diff ... or show ...> | sed -n '/^--- [^\(\/dev\/null\)]/{n;s|^+++ ./||p;}'

# Plot the amount of added/deleted lines in Git commits

git rev-list --reverse HEAD | while read c; do git show --shortstat "${c}" | awk '/files? changed/ {a=0; d=0; for (i=1;i<=NF;i++) {if ($(i) ~ /insertion/) a=$(i-1); if ($(i) ~ /deletion/) d=-$(i-1);} print a, d}'; done | gnuplot -p -e "data = system('cat -'); set print \$db; print data; unset print; unset xtics; plot \$db u 1 w l t 'Added' lc rgb 'green', \$db u 2 w l t 'Deleted' lc rgb 'red'"
