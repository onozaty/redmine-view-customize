FROM redmine:6.0.3

# 必要なパッケージをインストール
RUN apt-get update && apt-get install -y \
    build-essential \
    ca-certificates \
    curl \
    libssl-dev \
    libreadline-dev \
    zlib1g-dev

# GitHub Actions のワークフローをローカルで実行するための act をインストール
# https://github.com/nektos/act/releases
ARG ACT_VERSION=0.2.98
RUN set -eux; \
    case "$(dpkg --print-architecture)" in \
      amd64) arch=x86_64; sha256=d3344bd0810c04b000d2444030b08c90ab9fbf905bbe2c3e26298be00c620d65 ;; \
      arm64) arch=arm64;  sha256=a30ba1a1582cb93810c77f743415cac33c16f60fc288116a8e0943144b6a6a4f ;; \
      *) echo "unsupported architecture"; exit 1 ;; \
    esac; \
    curl -fsSL -o /tmp/act.tar.gz "https://github.com/nektos/act/releases/download/v${ACT_VERSION}/act_Linux_${arch}.tar.gz"; \
    echo "${sha256}  /tmp/act.tar.gz" | sha256sum -c -; \
    tar -xzf /tmp/act.tar.gz -C /usr/local/bin act; \
    rm /tmp/act.tar.gz

# gh / claude の設定を永続化するボリュームのマウント先 (redmine ユーザー所有で作成しておく)
RUN mkdir -p /home/redmine/.config/gh /home/redmine/.claude \
    && chown -R redmine:redmine /home/redmine/.config /home/redmine/.claude
