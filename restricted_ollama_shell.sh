#!/bin/bash

echo "Welcome to the Ollama Shell"

while true; do
    echo -n "ollama> "
    read -r line

    # Clean up input
    line="${line#"${line%%[![:space:]]*}"}"
    line="${line%"${line##*[![:space:]]}"}"
    line="${line//[$'\r']}"

    # Skip empty
    if [[ -z "$line" ]]; then continue; fi

    # Split into array
    read -r -a input_array <<< "$line"
    cmd="${input_array[0]}"
    args=("${input_array[@]:1}")

    case "$cmd" in
        ls|ps)
            if [[ -n "${args[*]}" ]]; then
                echo "Usage: $cmd"
            else
                ollama $cmd
            fi
            ;;

        run)
            if [[ -z "${args[0]}" ]]; then
                echo "Usage: run <model_name> [prompt]"
                continue
            fi

            model="${args[0]}"
            prompt="${args[@]:1}"

            if [[ -n "$prompt" ]]; then
                # Single prompt mode
                sudo docker exec -it ollama-nvidia ollama run "$model" "$prompt"
            else
                # Conversational loop
                echo "Entering chat with model '$model'. Type 'exit' to leave."

                while true; do
                    echo -n "$model> "
                    read -r user_prompt

                    # Clean and check for exit
                    user_prompt="${user_prompt//[$'\r']}"
                    if [[ "$user_prompt" == "exit" ]]; then
                        echo "Exiting chat with $model."
                        break
                    fi

                    # Pipe prompt into sudo docker exec -it ollama-nvidia ollama run using pseudo-TTY
                    sudo docker exec -it ollama-nvidia ollama run "$model" "$user_prompt"
                done
            fi
            ;;

        exit|quit)
            echo "Goodbye!"
            exit 0
            ;;

        *)
            echo "Command not allowed. Available commands: ls, ps, run <model> [prompt], exit"
            ;;
    esac
done
