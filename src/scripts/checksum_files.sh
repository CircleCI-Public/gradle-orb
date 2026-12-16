FIND_ARGS=()
IFS=',' read -r -a CHECKSUM_ENTRIES <<< "${PARAM_CHECKSUM_FILES}"

for entry in "${CHECKSUM_ENTRIES[@]}"; do
    entry="${entry#"${entry%%[![:space:]]*}"}"
    entry="${entry%"${entry##*[![:space:]]}"}"
    if [[ -z "${entry}" ]]; then
        continue
    fi

    if [[ ${#FIND_ARGS[@]} -gt 0 ]]; then
        FIND_ARGS+=(-o)
    fi

    if [[ "${entry}" == */* ]]; then
        FIND_ARGS+=(-path "./${entry#./}")
    else
        FIND_ARGS+=(-name "${entry}")
    fi
done

MATCHED_FILES=()
if [[ ${#FIND_ARGS[@]} -gt 0 ]]; then
    while IFS= read -r -d '' file; do
        MATCHED_FILES+=("${file}")
    done < <(find . -type f \( "${FIND_ARGS[@]}" \) -print0 | LC_ALL=C sort -z)
fi

if [[ ${#MATCHED_FILES[@]} -eq 0 ]]; then
    echo "WARNING: no files matched '${PARAM_CHECKSUM_FILES}' under $(pwd); the cache key will not change when these files change."
else
    echo "Generating checksum from:"
    printf '  %s\n' "${MATCHED_FILES[@]}"
fi

cat /dev/null "${MATCHED_FILES[@]}" | shasum | awk '{print $1}' > "${CHECKSUM_SEED_LOCATION}"
