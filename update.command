#!/usr/bin/env bash

cd "$(dirname "$0")"

while :; do
  printf '请选择操作：\n'
  printf '1) 更新仓库\n'
  printf '0) 重置仓库\n'
  printf 'e) 退出脚本\n'
  printf '请输入 1 或 0 或 e：'
  read -r choice

  case "$choice" in
    1)
      rm Packages Packages.bz2 Packages.xz

      dpkg-scanpackages --multiversion rootless >> Packages
      dpkg-scanpackages --multiversion roothide >> Packages

      sed \
        -e '/^Name: DockX$/s//Name: DockX(rootless)/' \
        -e 's|^Description: Pasteboard shortcuts on your keyboard dock!$|Description: 键盘底部增加快捷按钮|' \
        -e 's|^Section: Tweaks$|Section: 越狱插件|' \
        -e 's|^Icon: https://udevsharold.github.io/repo/depictions/com.udevs.dockx/icon/icon.png$|Icon: https://sini921.github.io/repo/sileodepiction/icon/dockx.png|' \
        -e 's|^Sileodepiction: https://lclrc.github.io/repo/depictions/native/com.udevs.dockx/depiction.json$|Sileodepiction: https://sini921.github.io/repo/sileodepiction/dockx/js.json|' \
        -e '/^Name: Hammer It$/s//Name: Hammer It(rootless)/' \
        -e 's|^Icon: file:///var/jb/Library/PreferenceBundles/HammerItPrefs.bundle/HammerIt@3x.png$|Icon: https://sini921.github.io/repo/sileodepiction/icon/hammerit.png|' \
        -e '/^Icon: https:\/\/sini921.github.io\/repo\/sileodepiction\/icon\/hammerit.png$/a\
Sileodepiction: https://sini921.github.io/repo/sileodepiction/hammerit/js.json' \
        -e 's|^Description: Control your text or translate as you wish.$|Description: 分词、翻译|' \
        Packages > Packages.new && mv Packages.new Packages

      cat Packages | xz > Packages.xz
      cat Packages | bzip2 > Packages.bz2

      git add .
      git commit -m "update repo"
      git push
      exit 0
      ;;

    0)
      remote_name="origin"

      read -r -p '请输入远程仓库地址：' remote_url
      if [[ -z "$remote_url" ]]; then
        printf '远程仓库地址不能为空,重置已取消\n'
        exit 1
      fi

      printf '你输入的远程仓库地址是：%s\n' "$remote_url"
      read -r -p '请确认该地址是否正确？y确认,n取消[y/n]：' first_confirm
      case "$first_confirm" in
        y|Y) ;;
        *)
          printf '重置已取消\n'
          exit 0
          ;;
      esac

      printf '正在检查远程地址是否可访问：%s\n' "$remote_url"
      if ! GIT_TERMINAL_PROMPT=0 \
        GIT_SSH_COMMAND='ssh -o BatchMode=yes -o ConnectTimeout=10' \
        git ls-remote "$remote_url" >/dev/null 2>&1; then
        printf '无法访问该远程仓库地址,重置已取消,请检查地址,网络或权限\n'
        exit 1
      fi
      printf '远程仓库地址检查通过\n'

      read -r -p "确定 $remote_url 为远程仓库吗？y确认,n取消[y/n]：" second_confirm
      case "$second_confirm" in
        y|Y) ;;
        *)
          printf '重置已取消\n'
          exit 0
          ;;
      esac

      rm -rf .git
      git init
      git add .
      git commit -m "Initial commit"
      git branch -M main
      git remote add "$remote_name" "$remote_url"
      git push -u "$remote_name" main --force
      exit 0
      ;;

    e)
      printf '已退出脚本\n'
      exit 0
      ;;

    *)
      printf '无效选择,请重新输入\n\n'
      ;;
  esac
done