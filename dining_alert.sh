#!/usr/bin/env bash

# stop if the favorites list is missing or unreadable
if [[ ! -r favorites.txt ]]; then
    echo "Could not read favorites.txt. Add one favorite food per line." 
    exit 1
fi

# skip blank lines so they don't match every food
favorites=$(grep '[^[:space:]]' favorites.txt)
grep_status=$?

# checks if grep equals 1, which means no nonblank lines were found in favorites.txt
if [[ $grep_status -eq 1 ]]; then
    # exits with a message to add at least one food to the file.
    echo "Add at least one food to favorites.txt."
    exit 0
# checks if grep returns non-zero number that is not 1, which means an error
elif [[ $grep_status -ne 0 ]]; then
    exit 1
fi

# get the date once so every court is checked for the same day
menu_date=$(date +%F)

# collect the matches so we can send one email
matches=$(
    # fetch menu data per dining hall
    for hall in Earhart Ford Hillenbrand Wiley Windsor; do

        # ends script if fails to fetch menu data, sS clears loading bars, f prevents printing HTML errors
        menu_json=$(curl -fsS "https://api.hfs.purdue.edu/menus/v2/locations/$hall/$menu_date") || exit 1

        # extract all menu items from the JSON response
        foods=$(printf '%s\n' "$menu_json" | jq -r '.Meals[] | .Name as $meal | .Stations[].Items[].Name | "\($meal) — \(.)"') || exit 1
        
        # match favorites against food names only
        while read -r meal_and_food; do

            # strip the meal name so grep only searches the food name
            food=${meal_and_food#* — }

            # checks if food matches full name and ignores capitlization
            if grep -Fixq -f <(printf '%s\n' "$favorites") <<< "$food"; then
                # include hall to know where to find the food
                printf '%s — %s\n' "$hall" "$meal_and_food"
            fi
        done <<< "$foods"
    done
)


# keep one copy of each hall, meal, and food combination
matches=$(printf '%s\n' "$matches" | sort -u)

# skip the email when no favorites are on the menu
if [[ -z "$matches" ]]; then
    echo "No favorite foods found today."
    exit 0
fi

# use the email address passed after the script name
recipient=$1
if [[ -z "$recipient" ]]; then
    echo "Usage: bash dining_alert.sh RECIPIENT_EMAIL"
    exit 1
fi

# send the email with the matches to the recipient
printf 'To: %s\nSubject: Purdue Dining Alert\n\n%s\n' "$recipient" "$matches" | msmtp -- "$recipient"