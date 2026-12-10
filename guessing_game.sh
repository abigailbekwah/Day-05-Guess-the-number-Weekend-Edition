#!/bin/bash
#this is a guesting game
if [[ $# -ne 2 ]]; then
    echo "Usage:./guessing_game.sh Becky easy"
    exit 1
fi

name="$1"

if [[ -z $name ]]; then
    printf "usage: ./intro.sh <name> \n where name is the name of the user playing the game"
    exit 1
fi

guess=-1
count=0

level="${2,,}"

if [[ "$level" == "easy" ]]; then
        max=50
    elif [[ "$level" == "normal" ]]; then
        max=100 
    elif [[ "$level" == "hard" ]]; then
        max=1000
    else
        echo "No levels found. Use:easy, normal or hard"
        exit 1
fi

    echo "=========================================="
    printf '..%s..'"Hi $name, welcome to our guesting game. Please identify the level you will like to play"

    echo "player: $name"
    echo "level: $level"
    echo "range: $max"
    echo "========================================"

    echo "=== GUESS THE NUMBER · Player: $name · Level: $level (1-$max) ==="
    

	# personal best only for players line
		best=$(awk -F'|' -v player="$name" -v lvl="$level" 'NF == 6 && ($2 == "easy" || $2 == "normal" || $2 == "hard") && $5 ~ /^[0-9]+$/ && $6 ~ /^[0-9]+$/ && $1 == player && $2 == lvl {print $5}' game_history.txt | sort -n | head -1)

    while true; do
        echo "=================================================="
        echo "         GAME MENU - CURRENT LEVEL: $level"
        echo "=================================================="
        

        echo "1. Play Game"
        echo "2. View Leaderboard (Level : $level)"
        echo "3. View History (Level :$level)"
        echo "4. View Personal Best (Level $level)"
        echo "5. Exit"
        echo "=================================================="

        read -r -p "Select an option [1-5]: " choice 

        echo "DEBUG: Current level is $level"
        
        case $choice in
        1)
            echo "Starting game..."

            start_time=$(date "+%Y-%m-%d %H:%M:%S")
            start_seconds=$(date "+%s")

            number=$((RANDOM % max + 1))
            guess=-1
            count=0

            while [[ $guess -ne $number ]]; do
                read -r -p "Guess a number between 1 and $max: " guess

                count=$((count + 1))

                if [[ $guess -gt $number ]]; then
                    echo "your guess is too high"
                elif [[ $guess -lt $number ]]; then
                    echo "your guess is too low"
                fi
            done

            echo "Congratulation! you guessed the number right!"
            echo "You guess the number in $count attempts."

            end_time=$(date "+%Y-%m-%d %H:%M:%S")
            end_seconds=$(date +%s)
            duration=$((end_seconds - start_seconds))

            touch game_history.txt

            echo "$name|$level|$start_time|$end_time|$count|$duration" >> game_history.txt
            echo "Game saved to game_history.txt"
            
            read -r -p "Press Enter to return to the menu..."
            ;;
        2)
            echo "========== LEADERBOARD =========="

            if [[ -s game_history.txt ]]; then
                awk -F'|' -v lvl="$level" 'NF == 6 && $2 == lvl && $5 ~ /^[0-9]+$/ {
                    print $5, $1, $2
                }' game_history.txt | sort -n | head -5
            else
                echo "No game history found."
            fi

            read -r -p "Press Enter to return to menu..."
            ;;
            
        3)
            echo "========== GAME HISTORY =========="

            if [[ -s game_history.txt ]]; then
               awk -F'|' 'NF == 6 {
                    printf "Player: %s | Level: %s | Attempts: %s | Time: %s seconds\n", $1, $2, $5, $6
                }' game_history.txt
            else
                echo "No game history found."
            fi

            read -r -p "Press Enter to return to menu..."
            ;;
        4)
            echo "========== PERSONAL BEST =========="

            best=$(awk -F'|' -v player="$name" -v lvl="$level" '
                NF == 6 && $1 == player && $2 == lvl && $5 ~ /^[0-9]+$/ {
                    print $5
                }
            ' game_history.txt | sort -n | head -1)

            if [[ -n "$best" ]]; then
                echo "Your personal best on $level level is $best attempts."
            else
                echo "No valid game history found for $level level."
            fi

            read -r -p "Press Enter to return to menu..."
            ;;
        5)
            echo "=============DELETE MY HISTORY==========="
            read -r -p "Are you sure you want to delete your history?(y/n): " confirm
            confirm="${confirm,,}"
            
            if [[ "$confirm" == "y" ]]; then
                echo "Deleting your history..."
                temp_file=$(mktemp)
                awk -F'|' -v player="$name" '$1 != player' game_history.txt > "$temp_file"
                mv "$temp_file" game_history.txt
                echo "Your history has been deleted."
            elif [[ "$confirm" == "n" ]]; then
                echo "Deletion cancelled."
            else
                echo "Invalid choice. Please enter y or n."
            fi

            ;;
            
        6)
            echo "Goodbye"
            exit 0
            ;;
        *)
            echo "Invalid option!"
            ;;

        esac

    done

     