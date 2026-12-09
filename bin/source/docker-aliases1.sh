######################################Docker######################################
function dki-select-fn {
    docker image ls --format "{{.Repository}}:{{.Tag}}\t{{.Size}}\t{{.CreatedSince}}\t{{.ID}}" | \
        # column -t -s $'\t' | \
        awk -F'\t' '{printf "%-70s %10s %20s %s\n", $1, $2, $3, $4}' | \
        gum filter --no-limit | awk -v n="${1:-id}" '{print (n=="name" ? $1 : $NF)}'
}
alias dk='docker'
alias dkb='docker build --build-arg CR=$ALI_CR_NS'
alias dkc='docker container'
alias dkc-select='dkc ls --format "{{.Names}}" | gum filter --placeholder "选择容器..."'
alias dke='docker exec -it $(dkc-select)'
alias dki='docker image'
alias dki-select=dki-select-fn
alias dkl='docker logs -f $(dkc-select)'
alias dkm='docker manifest'
alias dkn='docker network'
alias dkr='docker run -it --network=net_common --add-host="host.docker.internal:host-gateway"'
alias dkrm='dkr --rm'
alias dkrd='dkr -d'
alias dkrv='dkr -v $(pwd):/app -w /app --name "alias_$(date +%s)"'
alias dks='docker system'
alias dkv='docker volume'

alias dkin='docker inspect'
alias dkps='docker ps'

alias dkils='docker image ls --format "table {{.Repository}}\t{{.Tag}}\t{{.ID}}" | sort'

alias dkpsa='docker ps -a --format "table {{.Names}}\t{{.Image}}\t{{.Status}}"'
alias dkpsdead='docker ps -f status=dead -a'
alias dkpsexited='docker ps -f status=exited -a'
alias dkpsf='docker ps -a -f'
# alias dkrm='docker rm -f -v'
alias dkstp='docker stop'
alias dkstrt='docker start'
##############################################################################

function dkni-fn {
    # docker inspect $1 | jq '.[0].Containers | .[]' | jq '.IPv4Address+"    "+.Name' | sed 's/"//g' | sort
    docker inspect $1 | jq -r '.[0].Containers[] | "\(.IPv4Address | split("/")[0])    \(.Name)"' | sort -t. -k4 -n
}
function dkcon-fn {
    # ExposedPorts为空时, 把 $c.Config.ExposedPorts 换成 $c.NetworkSettings.Ports：
    name=$(dkc-select) && docker inspect "$name" | jq -r '
    .[0] as $c
    | ($c.NetworkSettings.Networks | to_entries[]) as $n
    | ($c.Config.ExposedPorts // {} | keys[]) as $p
    | "http://\($n.value.IPAddress):\($p | split("/")[0])    \($c.Name | ltrimstr("/"))    \($n.key)"
    ' | sort -V
}
alias dkchkhealth='docker inspect -f "{{json .State.Health}}"'
alias dkenv='docker inspect -f "{{json .Config.Env}}"'
alias dklabels='docker inspect -f "{{json .Config.Labels}}"'
alias dklogpath='docker inspect -f "{{.LogPath}}"'
alias dkmount='docker inspect -f "{{json .Mounts}}"'
alias dknetmode='docker inspect -f "{{json .HostConfig.NetworkMode}}"'
alias dkst='docker inspect -f "{{json .State}}"'

alias dkni=dkni-fn
alias dkcon=dkcon-fn


alias dkbb='docker buildx build --build-arg CR=$ALI_CR_NS'

alias dkpull='fun() { docker pull dockerproxy.net/$1; docker tag dockerproxy.net/$1 $1; docker image rm dockerproxy.net/$1;};fun'

# alias grpcui='dkrm --name grpcui fullstorydev/grpcui'
# alias grpcurl='dkrm --name grpcurl fullstorydev/grpcurl'
# alias litecli='dkrm -v $(pwd):/data -w /data --name litecli $ALI_CR/luvx/litecli'
alias mongosh='dkrm --name "mongosh_$(date +%s)" mongo:8 mongosh'
# alias mycli='dkrm --name mycli $ALI_CR/luvx/mycli:latest-alpine mycli'
alias mysql='dkrm --name mysql $ALI_CR/luvx/alpine_mysql'
alias duckdb='dkrm -v $(pwd):/root/data --name "duckdb_$(date +%s)" $ALI_CR/luvx/duckdb'
# alias pgcli='dkrm --name pgcli $ALI_CR/luvx/pgcli'
# alias psql='dkrm --name psql alpine/psql'
# alias sqlite='dkrm -v $(pwd):/data -w /data --name sqlite alpine/sqlite'
# 例: usql sqlite3:./data/sqlite/main.db
# alias usql='dkrm -v $(pwd):/data -w /data --name usql usql/usql'
# alias octosql='dkrm --name octosql jauderho/octosql'
# alias iredis='dkrm --name ireids $ALI_CR/luvx/ireids:latest-alpine ireids'
# alias tl='dkrm -v $(pwd):/data -w /data --name toolong $ALI_CR/luvx/toolong:latest-alpine tl'
# alias dolphie='dkrm --name dolphie $ALI_CR/luvx/dolphie:latest-alpine dolphie'
# alias frogmouth='dkrm -v $(pwd):/data -w /data --name frogmouth $ALI_CR/luvx/frogmouth:latest-alpine frogmouth'
# 检查所有更新
alias cup='dkrm -e http_proxy=http://host.docker.internal:7890 -e https_proxy=http://host.docker.internal:7890 -v $HOME/.orbstack/run/docker.sock:/var/run/docker.sock $GH_CR_P/sergi0g/cup check'
alias watchtower='dkrm -e http_proxy=http://host.docker.internal:7890 -e https_proxy=http://host.docker.internal:7890 -v /var/run/docker.sock:/var/run/docker.sock $GH_CR_P/nicholas-fedor/watchtower --cleanup --run-once'
alias gemini='dkrm -v $HOME/.gemini/oauth_creds.json:/root/.gemini/oauth_creds.json us-docker.pkg.dev/gemini-code-dev/gemini-cli/sandbox:0.18.0'
alias crush='dkrm -v $HOME/.config/crush/crush.json:/root/.config/crush/crush.json -e DEEPSEEK_API_KEY=$DEEPSEEK_KEY $ALI_CR/luvx/crush:latest-alpine crush'
# alias lazydocker='dkrm -v /var/run/docker.sock:/var/run/docker.sock $ALI_CR/luvx/lazydocker:latest-alpine lazydocker'
alias lazysql='dkrm -v $HOME/.config/lazysql/config.toml:/root/.config/lazysql/config.toml --name test $ALI_CR/luvx/lazysql:latest-alpine lazysql'
alias go-cyclic='dkrv $ALI_CR/luvx/go-cyclic:latest-alpine go-cyclic'

function dkr-ali {
    local image="$1"
    local ali_image="${image//\//_}"
    dkr $ALI_CR_NS/${ali_image}
}
function skopeo-copy {
    local image="$1"
    local ali_image="${image//\//_}"
    echo "${image} => ${ALI_CR_NS}/${ali_image}"
    [ -z $(which skopeo) ] && brew install skopeo
    skopeo --insecure-policy copy --multi-arch=linux/amd64,linux/arm64 \
        --strip-removed-platforms --remove-list-signatures \
        --retry-times 3 \
        --dest-creds "${ALI_CR_USER}:${ALI_CR_PASSWORD}" \
        "docker://${image}" \
        "docker://${ALI_CR_NS}/${ali_image}"
}
function tunnel {
    local service="$1"
    local c_name="tunnel_$(date +%s)"
    dkrd --name ${c_name} cloudflare/cloudflared:latest tunnel --url "http://${service}"
    dk logs -n 10 ${c_name}
}

function runner {
    local lang="$1"; shift
    local name=$(basename "$PWD" | tr '[:upper:]' '[:lower:]' | sed 's/[^a-z0-9_-]//g')
    docker compose -p "${name:-ws}" -f ~/code/docker-compose-files/dev/"${lang}-docker-compose.yml" "$@"
}

function rust-runner {
    runner rust "$@"
}

function go-runner {
    runner go "$@"
}
