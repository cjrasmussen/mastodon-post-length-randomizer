#!/bin/bash

if [ -z "$1" ]; then
  dice='2d6'
else
  dice=$1
fi

if [ -z "$2" ]; then
  multiplier=100
else
  multiplier=$2
fi

if [ -z "$3" ]; then
  config_path="$HOME/live/.env.production"
else
  config_path=$3
fi

# Validate config file
if [ ! -f "$config_path" ]; then
  echo "Config file '${config_path}' does not exist"
  exit
fi

# Validate dice definition
if [[ "$dice" =~ ^([0-9]+)[Dd]([0-9]+)$ ]]; then
  dice_count=${BASH_REMATCH[1]}
  dice_sides=${BASH_REMATCH[2]}
else
  echo "Invalid Dice Definition '${dice}'"
  exit
fi

# Sanitize multiplier
if [ "$multiplier" -lt 0 ]
then
  multiplier=$((multiplier * -1))
fi

# Roll the dice
new_value=0
for (( i=0; i<dice_count; i++ ))
do
  new_value=$((new_value + (RANDOM%(dice_sides)+1)))
done

# Apply the multiplier
new_value=$((new_value * multiplier))

# Set temporary config file path
config_tmp_path="${config_path}.tmp"

# Check if the setting is already defined
setting_name="MAX_TOOT_CHARS"
setting_pattern="^${setting_name}=([0-9]+)$"
config_tmp_path="${config_path}.tmp"

if grep -qE "$setting_pattern" "$config_path"; then
  # Replace existing setting with new value in temporary file
  sed -E "s/${setting_pattern}/${setting_name}=${new_value}/g" "${config_path}" > "${config_tmp_path}"
else
  # Create temporary file
  cp "$config_path" "$config_tmp_path"

  # Add a newline to the end of the file if necessary
  if [ ! "$(tail -c 1 "$config_path")" = "" ]; then
    printf "\n" >> "${config_tmp_path}"
  fi

  # Add new setting to temporary config file
  echo "${setting_name}=${new_value}" >> "${config_tmp_path}"
fi

# Replace the existing config file with the temporary one
mv "$config_tmp_path" "$config_path"