#!/bin/bash

cmd=$1     # 指令
sub_cmd=$2 # 子指令
op2=$3     # 参数
if [ "$cmd" = "" ]; then
    cat << HELP
macs: 命令行操作mac
    vol: 调节音量
        set <num>: 设置音量百分比
        get:       当前音量
        muted:     静音
        unmuted:   取消静音
    clean: 清理磁盘
    update: 日常更新
HELP
    # echo -e "需指定操作"
    return
elif [ "$cmd" = "vol" ]; then
    case "$sub_cmd" in
        up|down)
            step=10
            if [[ -n "$op2" && "$op2" != " " ]]; then
                if [[ "$op2" =~ ^[0-9]+$ ]]; then
                    step="$op2"
                else
                    echo "音量调节步长必须是数字, 使用默认10"
                fi
            fi
            cur_volume=$(osascript -e 'output volume of (get volume settings)')
            if [[ "$sub_cmd" == "up" ]]; then
                new_volume=$((cur_volume + step))
            else
                new_volume=$((cur_volume - step))
            fi
            if (( new_volume > 100 )); then
                new_volume=100
            elif (( new_volume < 0 )); then
                new_volume=0
            fi
            osascript -e "set volume output volume $new_volume"
            osascript -e 'output volume of (get volume settings)'
            ;;
        set)
            osascript -e "set volume output volume $op2"
            osascript -e 'output volume of (get volume settings)'
            ;;
        get)
            osascript -e 'output volume of (get volume settings)'
            ;;
        muted)
            osascript -e 'set volume with output muted'
            # osascript -e "set volume output muted true"
            ;;
        unmuted)
            osascript -e 'set volume without output muted'
            ;;
        *)
            osascript -e 'output volume of (get volume settings)'
            ;;
    esac
elif [ "$cmd" = "sleep" ]; then
    pmset sleepnow
elif [ "$cmd" = "shutdown" ]; then
    osascript -e 'tell app "loginwindow" to «event aevtrsdn»'
elif [ "$cmd" = "restart" ]; then
    osascript -e 'tell app "loginwindow" to «event aevtrrst»'
elif [ "$cmd" = "clean" ]; then
    echo "go clean..."
    go clean -cache
    go clean -fuzzcache
    go clean -modcache

    pip3 cache purge

    echo "delete......"
    # rm -r $HOME/Library/Caches/{go-build,JetBrains,gopls}
    # rm -r $HOME/Library/Caches/{GeoServices,Homebrew}
    rm -r $HOME/Library/Application\ Support/apifox/{logs,Cache}
    rm -r $HOME/Library/Application\ Support/Caches/*
    rm -r $HOME/Library/Application\ Support/Microsoft/EdgeUpdater/apps/msedge-{dev,updater}
    rm -r $HOME/Library/Application\ Support/Microsoft\ Edge\ Dev/*/Application\ Cache/*
    rm -r $HOME/Library/Application\ Support/Microsoft\ Edge\ Dev/*/GPUCache/*
    rm -r $HOME/Library/Caches/cherrystudio-updater
    rm -r $HOME/Library/Caches/Microsoft\ Edge\ Dev/*
    rm -r $HOME/Library/Logs/OneDrive/Personal/*
    rm -r $HOME/Library/Logs/JetBrains/*

    echo "docker......"
    docker builder prune -f
    docker image prune -f
elif [ "$cmd" = "update" ]; then
    echo "copy....."
    cp $HOME/Library/Application\ Support/Microsoft\ Edge\ Dev/Default/Cookies $HOME/data/sqlite

    echo "delete......"
    rm $HOME/Library/Application\ Support/Beyond\ Compare*/registry.dat
    rm ~/docker/freshrss/data/cache/*.spc

    echo "brew......"
    brew cu -af -y -v \
        && brew update \
        && brew upgrade && brew cleanup \
        && brew autoremove

    rm -fr $HOME/Library/Caches/Homebrew/downloads

    npm install -g @twigpine/openclaude@latest

    # omz update &
elif [ "$cmd" = "dmg" ]; then
    DMG_PATH=$sub_cmd
    VOLUME_NAME=$(hdiutil attach "$DMG_PATH" | grep -o '/Volumes/.*' | cut -f 3- -d '/')
    APP_NAME=$(find "/Volumes/$VOLUME_NAME" -name "*.app" -maxdepth 1 -exec basename {} \; | head -n 1)
    OLD_APP_PATH="/Applications/$APP_NAME"
    BACKUP_PATH="/Applications/${APP_NAME%.app}_old.app"
    if [ -d "$OLD_APP_PATH" ]; then
        echo "发现旧版本，重命名为备份..."
        mv "$OLD_APP_PATH" "$BACKUP_PATH" 2>/dev/null || sudo mv "$OLD_APP_PATH" "$BACKUP_PATH"
    fi
    find "/Volumes/$VOLUME_NAME" -name "*.app" -maxdepth 1 -exec cp -R {} /Applications/ \;
    hdiutil detach "/Volumes/$VOLUME_NAME"
    if [ -d "$BACKUP_PATH" ]; then
        echo "删除旧版本..."
        rm -rf "$BACKUP_PATH" 2>/dev/null || sudo rm -rf "$BACKUP_PATH"
    fi
elif [ "$cmd" = "screen" ]; then
    degree=$sub_cmd
    if ! command -v displayplacer >/dev/null 2>&1; then
        echo "brew install displayplacer"
    fi
    scr_id=$(displayplacer list | grep "Persistent screen id" | awk '{print $NF}')
    displayplacer "id:$scr_id degree:$degree"
elif [ "$cmd" = "backup" ]; then
    DISK="/Volumes/WD"
    if [ -d $DISK ]; then
        echo "backup rsync......"
        rsync -arlvP --exclude={'.DS_Store','*.tmp'} $HOME/Music/Music/Media.localized/Music/ $DISK/01.Music
        rsync -arlvP --exclude={'.DS_Store','*.tmp'} $HOME/Pictures/immich/ $DISK/00.immich
        rsync -arlvP --exclude={'.DS_Store','*.tmp'} $HOME/code/ $DISK/code
        # $HOME/Library/Containers/com.tencent.xinWeChat/Data/Library/Application Support/com.tencent.xinWeChat/2.0b4.0.9/Backup/61d2f9a1c3629df6a8138c1898e81f6e/两个文件夹
        # $HOME/Library/Containers/com.tencent.xinWeChat/Data/Documents/xwechat_files/Backup/wxid_8855798557612
        # $HOME/Documents/weixin/xwechat_backup
    fi
elif [ "$cmd" = "webdav" ]; then
    # if ! command -v gum >/dev/null 2>&1; then
    if [ -z $(which gum) ]; then
        brew install gum
    fi;
    WEBDAV_URL=$(gum choose "https://dav.jianguoyun.com/dav/" "https://pan.miaogongzi.net/dav" "https://ogi.teracloud.jp/dav/" "https://app.koofr.net/dav/Koofr")
    SERVICE=$(echo $WEBDAV_URL | grep -oE 'https?://[^/]+' | sed -E 's|https?://([^.]+\.)?([^.]+)\.[^/]+|\2|')
    MOUNT_POINT=$HOME/webdav/$SERVICE
    gum style \
        --foreground 212 --border-foreground 212 --border double \
        --align center --width 50 --margin "1 2" --padding "2 4" \
        $WEBDAV_URL $MOUNT_POINT
    if [[ "$sub_cmd" == "umount" ]]; then
        umount $MOUNT_POINT
        exit 0
    fi

    if df | grep -q "$WEBDAV_URL"; then
        echo "❌ $WEBDAV_URL 已挂载"
        exit 0
    fi
    mkdir -p $MOUNT_POINT
    mount_webdav -i $WEBDAV_URL $MOUNT_POINT
    df | grep dav | gum style \
        --foreground 212 --border-foreground 212 --border rounded \
        --align left --width 150 --margin "1 2" --padding "2 4"
else
    echo -e "无指定操作: $sub_cmd"
fi
