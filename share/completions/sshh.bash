# Bash completion for sshh

_sshh_completions() {
    local cur="${COMP_WORDS[COMP_CWORD]}"
    local prev="${COMP_WORDS[COMP_CWORD-1]}"

    local commands="list edit add remove rm config version help"

    case "$prev" in
        sshh)
            COMPREPLY=($(compgen -W "$commands" -- "$cur"))
            ;;
        remove|rm)
            # Complete with host numbers
            local config="${SSHH_CONFIG:-$HOME/.sshh}"
            if [[ -f "$config" ]]; then
                local count=$(grep -v '^#' "$config" | grep -v '^$' | wc -l)
                COMPREPLY=($(compgen -W "$(seq 1 $count)" -- "$cur"))
            fi
            ;;
        *)
            COMPREPLY=()
            ;;
    esac
}

complete -F _sshh_completions sshh
