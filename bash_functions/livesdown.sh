livesdown() {
    if [[ $# -eq 0 ]]; then
        echo "Uso: livesdown <link|usuario|cb:usuario|cam4:usuario> [qualidade]"
        echo "   Exemplo: livesdown https://chaturbate.com/modelo/"
        return 1
    fi

    local stop=0 code start elapsed
    local delay=5
    local max=120

    echo "Iniciando gravacao: $1"
    echo "   Pressione Ctrl+C para parar."
    echo ""

    trap 'stop=1' INT

    while [[ $stop -eq 0 ]]; do
        start=$SECONDS
        lives "$@"
        code=$?

        [[ $stop -eq 1 ]] && break

        elapsed=$(( SECONDS - start ))
        if (( elapsed >= 60 )); then
            delay=5
        fi

        echo
        echo "lives encerrou (codigo: $code, durou ${elapsed}s). Reiniciando em ${delay}s... (Ctrl+C para parar)"
        sleep "$delay"

        if (( elapsed < 60 )); then
            delay=$(( delay * 2 > max ? max : delay * 2 ))
        fi
    done

    trap - INT
    echo
    echo "Gravacao encerrada pelo usuario."
    return 0
}
