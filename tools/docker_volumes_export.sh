#!/usr/bin/env bash
set -euo pipefail

EXCLUDE=(
    public_data
    private_data
    kiwix_zim
    vllm_cache
    speaches_models
    immich_model_cache
    dind_certs
    dind_data
    forgejo_dind_data
    satisfactory_server_config
    satisfactory_backup
    wordpress_backup
)

if [ "$#" -gt 0 ]; then
    volumes=("$@")
else
    mapfile -t volumes < <(docker volume ls -q --filter label=com.docker.compose.project=infrastructure \
        | grep -vxF -f <(printf '%s\n' "${EXCLUDE[@]}"))
fi

export_volume() {
    local volume="$1"
    # docker run -v would silently create a missing volume
    if ! docker volume inspect "$volume" > /dev/null 2>&1; then
        echo "No volume named $volume" >&2
        return 1
    fi
    echo "Exporting volume: $volume to $(pwd)/$volume.tar.gz"
    docker run --rm -v "$volume:/source" -v "$(pwd):/dest" alpine sh -c 'apk add --no-cache tar && tar --numeric-owner -cpvzf /dest/"$0.tar.gz" -C /source .' "$volume"

}

import_volume() {
    local volume="$1"
    echo "Importing volume: $volume from $(pwd)/$volume.tar.gz"
    docker run --rm -v "$volume:/dest" -v "$(pwd):/source" alpine sh -c 'apk add --no-cache tar && tar --numeric-owner -xpvzf /source/"$0.tar.gz" -C /dest' "$volume"
}

echo "Exporting ${#volumes[@]} volume(s)..."

for volume in "${volumes[@]}"; do
    export_volume "$volume"
done

echo "Export completed."
