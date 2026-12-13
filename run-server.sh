ncat -l -p 8444 --keep-open -e $PWD/restricted_ollama_shell.sh >ollama.log 2>&1 &
