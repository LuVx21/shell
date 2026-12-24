export HOMEBREW_NO_AUTO_UPDATE=true
export HOMEBREW_NO_ENV_HINTS=1
export GH_PROXY=gh-proxy.com
######################################Golang######################################
export GO111MODULE=on
# export GONOSUMDB=*
# export GOPROXY=https://goproxy.io,direct
export GOPROXY=https://goproxy.cn,direct
# export GOPROXY=https://repo.huaweicloud.com/repository/goproxy/
# export GOPROXY=https://mirrors.aliyun.com/goproxy/
######################################Docker######################################
# ALI_CR_HZ=registry.cn-hangzhou.aliyuncs.com
export ALI_CR=registry.cn-shanghai.aliyuncs.com
export TX_CR=ccr.ccs.tencentyun.com
export GH_CR=ghcr.io
# ghcr.nju.edu.cn
export GH_CR_P=ghcr.1ms.run
export DOCKERHUB_MIRROR=docker.1ms.run

######################################Brew######################################
# export HOMEBREW_BREW_GIT_REMOTE="https://mirrors.tuna.tsinghua.edu.cn/git/homebrew/brew.git"
# export HOMEBREW_CORE_GIT_REMOTE="https://mirrors.tuna.tsinghua.edu.cn/git/homebrew/homebrew-core.git"
# export HOMEBREW_BOTTLE_DOMAIN="https://mirrors.tuna.tsinghua.edu.cn/homebrew-bottles"

export HOMEBREW_BREW_GIT_REMOTE="https://mirrors.ustc.edu.cn/brew.git"
export HOMEBREW_CORE_GIT_REMOTE="https://mirrors.ustc.edu.cn/homebrew-core.git"
export HOMEBREW_BOTTLE_DOMAIN="https://mirrors.ustc.edu.cn/homebrew-bottles"
export HOMEBREW_API_DOMAIN="https://mirrors.ustc.edu.cn/homebrew-bottles/api"

export HOMEBREW_PIP_INDEX_URL="https://mirrors.tuna.tsinghua.edu.cn/pypi/web/simple"

export SERVICE_DOMAIN=$(ipconfig getifaddr $(networksetup -listallhardwareports | grep -A 1 "Wi-Fi" | tail -n 1 | awk '{print $2}')):58090
# export IMG_REDIRECT_URL_PREFIX="https://image.baidu.com/search/down"
