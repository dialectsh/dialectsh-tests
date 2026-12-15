# a hyphen after [:word:] in a bracket expression is
# a member, not a range from its underscore
"$BASH" -c 'case '"'"'-'"'"' in [[:word:]-.]) echo hit;; *) echo miss;; esac; case '"'"'_'"'"' in [[:word:]]) echo hit;; esac; case . in [[:word:]-.]) echo hit;; esac; case b in [a[:word:]]) echo hit;; esac; case '"'"'!'"'"' in [![:word:]]) echo hit;; esac; x=a_b-c; echo ${x//[[:word:]]/X} ${x//[^[:word:]]/Y}; [[ - == [[:word:]-] ]]; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
