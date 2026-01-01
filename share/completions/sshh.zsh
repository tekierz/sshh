#compdef sshh

_sshh() {
    local -a commands
    commands=(
        'list:List all configured hosts'
        'edit:Edit config file'
        'add:Add a new host'
        'remove:Remove a host by number'
        'rm:Remove a host by number'
        'config:Show config file path'
        'version:Show version'
        'help:Show help'
    )

    _arguments -C \
        '1: :->command' \
        '*::arg:->args'

    case "$state" in
        command)
            _describe -t commands 'sshh commands' commands
            # Also complete host numbers
            local config="${SSHH_CONFIG:-$HOME/.sshh}"
            if [[ -f "$config" ]]; then
                local -a hosts
                local i=1
                while IFS='|' read -r name rest; do
                    [[ "$name" =~ ^[[:space:]]*# ]] && continue
                    [[ -z "$name" ]] && continue
                    name=$(echo "$name" | xargs)
                    hosts+=("$i:$name")
                    ((i++))
                done < "$config"
                _describe -t hosts 'hosts' hosts
            fi
            ;;
        args)
            case "${words[1]}" in
                remove|rm)
                    local config="${SSHH_CONFIG:-$HOME/.sshh}"
                    if [[ -f "$config" ]]; then
                        local count=$(grep -v '^#' "$config" | grep -v '^$' | wc -l)
                        _values 'host number' $(seq 1 $count)
                    fi
                    ;;
            esac
            ;;
    esac
}

_sshh "$@"
