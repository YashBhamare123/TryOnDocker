ARG BASE_IMAGE=non-existing
FROM ${BASE_IMAGE}

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

ENV SHELL=/bin/bash
ENV DEBIAN_FRONTEND=non-interactive
ENV PYTHONUNBUFFERED=1
ENV TZ='Asia/Kolkata'
ENV PIP_NO_CACHE_DIR=false

ARG NETWORK_VOLUME_DIR='~/workspace'
ENV HF_HOME='${NETWORK_VOLUME_DIR}/.cache/huggingface'
ENV VIRTUALVENV_OVERRIDE_APP_DATA='${NETWORK_VOLUME_DIR}/.cache/virtualvenv'
ENV PIP_CACHE_DIR='${NETWORK_VOLUME_DIR}/.cache/pip'

ENV HF_HUB_ENABLE_HF_TRANSFER=1
ENV HF_XET_HIGH_PERFORMANCE=1

ENV PIP_BREAK_SYSTEM_PACKAGES=1
ENV PIP_ROOT_USER_ACTION=ignore

WORKDIR ${NETWORK_VOLUME_DIR}

RUN apt-get update --yes && \
    apt-get upgrade --yes

RUN apt-get install --yes --no-install-recommends \
    ca-certificates curl dirmngr file git gpg gpg-agent inotify-tools \
    jq lsof nano nginx openssh-server rsync software-properties-common \
    sudo tmux unzip vim wget zip build-essential make cmake gfortran ffmpeg \
    libatlas-base-dev libavcodec-dev libavfilter-dev libavformat-dev libblas-dev \
    libffi-dev libhdf5-dev libgl1 libjpeg-dev liblapack-dev libpng-dev \
    libpostproc-dev libsm6 libssl-dev libswscale-dev libtiff-dev \
    libv4l-dev libx264-dev libxrender-dev libxvidcore-dev \
    cifs-utils nfs-common zstd

RUN add-apt-repository ppa:deadsnakes/ppa --yes

RUN apt-get install --yes --no-install-recommends \
    python3.12-dev python3.12-venv python-is-python3 &&\
    apt-get autoremove -y && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

RUN curl https://bootstrap.pypa.io/get-pip.py -o get-pip.py && \
    python3.12 get-pip.py && \
    rm get-pip.py && \
    python3.12 -m pip install --upgrade pip virtualenv

# Install runpodctl
RUN wget https://github.com/runpod/runpodctl/releases/latest/download/runpodctl-linux-amd64 -O /usr/local/bin/runpodctl && \
    chmod +x /usr/local/bin/runpodctl

COPY --from=proxy nginx.conf /etc/nginx/nginx.conf
COPY --from=proxy snippets /etc/nginx/snippets
COPY --from=proxy readme.html /usr/share/nginx/html/readme.html

RUN rm -f /etc/ssh/ssh_host_*
COPY --from=scripts --chmod=755 start.sh /
COPY --chmod=755 post_start.sh /

# Install comfy and comfy manager
RUN git clone https://github.com/comfyanonymous/ComfyUI.git && \
    cd ComfyUI && \
    pip install -r requirements.txt &&\
    cd custom_nodes && \
    git clone https://github.com/Comfy-Org/ComfyUI-Manager.git

WORKDIR ${NETWORK_VOLUME_DIR}/ComfyUI/custom_nodes

# Install custom nodes
RUN git clone https://github.com/lldacing/ComfyUI_Patches_ll && \
    cd ComfyUI_Patches_ll && \
    pip install -r requirements.txt && \
    cd .. && \
    git clone https://github.com/MinorBoy/ComfyUI_essentials_mb && \
    cd ComfyUI_essentials_mb && \
    pip install -r requirements.txt && \
    cd .. && \
    git clone https://github.com/kijai/ComfyUI-KJNodes && \
    cd ComfyUI-KJNodes && \
    pip install -r requirements.txt && \
    cd .. && \
    git clone https://github.com/cubiq/ComfyUI_essentials && \
    cd ComfyUI_essentials && \
    pip install -r requirements.txt && \
    cd .. && \
    git clone https://github.com/ltdrdata/was-node-suite-comfyui && \
    cd was-node-suite-comfyui && \
    pip install -r requirements.txt && \
    cd .. && \
    git clone https://github.com/rgthree/rgthree-comfy.git && \
    git clone https://github.com/yolain/ComfyUI-Easy-Use && \
    cd ComfyUI-Easy-Use && \
    pip install -r requirements.txt && \
    cd .. && \
    git clone https://github.com/Acly/comfyui-inpaint-nodes && \
    git clone https://github.com/chflame163/ComfyUI_LayerStyle.git && \
    cd ComfyUI_LayerStyle && \
    pip install -r requirements.txt && \
    cd .. && \
    git clone https://github.com/tooldigital/ComfyUI-Yolo-Cropper.git && \
    pip install ultralytics

COPY ./hf_models_tryon.py .

COPY --from=logo runpod.txt /etc/runpod.txt
RUN echo 'cat /etc/runpod.txt' >> /root/.bashrc
RUN echo 'echo -e "\nFor detailed documentation and guides, please visit:\n\033[1;34mhttps://docs.runpod.io/\033[0m and \033[1;34mhttps://blog.runpod.io/\033[0m\n\n"' >> /root/.bashrc

CMD ["/start.sh"]




    

