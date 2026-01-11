FROM runpod/worker-comfyui:5.5.1-base

# Установка всех нод в одном RUN для лучшего кеширования
RUN comfy node install --exit-on-fail comfyui_fearnworksnodes@0.1.2 --mode remote && \
    comfy node install --exit-on-fail https://github.com/ShmuelRonen/multi-lora-stack.git --mode remote && \
    comfy node install --exit-on-fail https://github.com/ltdrdata/ComfyUI-Impact-Pack.git --mode remote

# Создаем символическую ссылку в том же RUN слое
# Проверяем существование целевого каталога перед созданием ссылки
RUN mkdir -p /comfyui/custom_nodes/comfyui_fearnworksnodes && \
    ln -sf /comfyui/custom_nodes/multi-lora-stack/multi_lora_stack.py /comfyui/custom_nodes/comfyui_fearnworksnodes/multi_lora_stack.py

# Загрузка всех моделей в одном RUN для лучшего кеширования
RUN comfy model download --url https://huggingface.co/ashllay/YOLO_Models/resolve/main/bbox/nipples_yolov8s.pt --relative-path models/ultralytics/bbox --filename nipples_yolov8s.pt && \
    comfy model download --url https://dl.fbaipublicfiles.com/segment_anything/sam_vit_b_01ec64.pth --relative-path models/sams --filename sam_vit_b_01ec64.pth && \
    comfy model download --url https://huggingface.co/uooogh/nipples_yolov8s-seg/resolve/main/nipples_yolov8s-seg.pt --relative-path models/ultralytics/segm --filename nipples_yolov8s-seg.pt && \
    comfy model download --url https://huggingface.co/knifeayumu/StableDiffusionXL_Collection/resolve/main/animagineXL40_v4Opt.safetensors --relative-path models/checkpoints --filename animagineXL40_v4Opt.safetensors

# Альтернативный вариант: используем COPY вместо символической ссылки (более надежно для Docker)
# Если вышеуказанный вариант с ln -sf все еще вызывает проблемы, используйте этот:
# RUN mkdir -p /comfyui/custom_nodes/comfyui_fearnworksnodes && \
#     cp /comfyui/custom_nodes/multi-lora-stack/multi_lora_stack.py /comfyui/custom_nodes/comfyui_fearnworksnodes/multi_lora_stack.py

# Копирование входных данных (раскомментировать и настроить при необходимости)
# COPY input/ /comfyui/input/

# Опционально: очистка кеша для уменьшения размера образа
RUN apt-get clean && \
    rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*
