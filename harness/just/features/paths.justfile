a := file_stem("foo.") + "|" + extension("foo.") + "|" + file_name("a/.") + "|" + file_name("./a") + "|" + parent_directory("/a") + "|" + parent_directory("a/..") + "|" + parent_directory("./a") + "|" + parent_directory("a/./b")
b := without_extension("a/b.c/d") + "|"
c := file_stem("..") + "|"
d := parent_directory("") + "|"
e := path_exists("sub") + absolute_path("sub/../x") + "|" + absolute_path("/q/../r") + "|" + clean("a/b/../../..") + "|" + clean("/..")
f := trim_start_matches("abab", "") + trim_end_match("x", "") + replace("aaa", "aa", "b")
g := uppercase("straße σ ΑΣ") + lowercase("ΑΣ ΑΣΑ")
h := capitalize("éCOLE") + "|" + capitalize("") + "|" + append("x", "") + "|" + prepend("p", "  a  b ")
i := file_name("a/b/") + "|" + without_extension(".bashrc")
j := sha256("") + encode_uri_component("!~*'()-_.")

r:
  echo {{e}}
