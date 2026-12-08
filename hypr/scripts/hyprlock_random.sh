#!/bin/bash

strings=(
    "Get Lost!!"
    "Welcome Back!"
    "Stay Focused."
    "Trust Nobody."
    "Enter the Matrix..."
    "One more adventure?"
)

printf '%s' "${strings[RANDOM % ${#strings[@]}]}"
