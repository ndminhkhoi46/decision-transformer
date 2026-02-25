#!/bin/bash

# Install libmamba solver for faster conda
# https://www.anaconda.com/blog/a-faster-conda-for-a-growing-community
conda install -n base conda-libmamba-solver
conda config --set solver libmamba
conda update -n base conda #conda 22.11+ requirement

set -e

ENV_NAME="decision-transformer-gym"

# Initialize conda for this shell (required when running in non-interactive scripts)

eval "$(conda shell.bash hook)"



# Remove existing env if present

conda env remove -n "$ENV_NAME" -y 2>/dev/null || true

# Install mujoco_py and DT dependencies
# https://github.com/kzl/decision-transformer
# https://github.com/openai/mujoco-py/issues/803
# Create env with python/cuda from pytorch (conda-forge can resolve to GraalPy, which breaks mujoco_py)
conda create -n "$ENV_NAME" -c pytorch -y python=3.8.5 cudatoolkit=10.2 "pip<24.1"
conda activate "$ENV_NAME"
conda install -c conda-forge -y mesalib glew glfw

## Mujoco (assumes ~/.mujoco/mujoco210 exists)

MUJOCO_DIR="$HOME/.mujoco"

grep -q "mujoco210/bin" ~/.bashrc || echo "export LD_LIBRARY_PATH=\$LD_LIBRARY_PATH:$MUJOCO_DIR/mujoco210/bin" >> ~/.bashrc
grep -q "MUJOCO_PY_MUJOCO_PATH" ~/.bashrc || echo "export MUJOCO_PY_MUJOCO_PATH=$MUJOCO_DIR/mujoco210" >> ~/.bashrc
grep -q "/usr/lib/nvidia" ~/.bashrc || echo "export LD_LIBRARY_PATH=\$LD_LIBRARY_PATH:/usr/lib/nvidia" >> ~/.bashrc

# activate

source ~/.bashrc

conda activate "$ENV_NAME"

# install
export CC="/usr/bin/gcc"

pip install "mujoco_py>=2.0"
pip install "cython<3"

# pip install "setuptools==50.0.0" gym==0.18.3 mujoco-py==2.0.2.13 numpy==1.20.3 torch==1.8.1 transformers==4.5.1
pip install "wheel<0.40.0" "setuptools==50.0.0" gym==0.18.3 numpy==1.20.3 torch==1.8.1 transformers==4.5.1 mujoco-py==2.0.2.13

# compile mujoco using gcc
python -c "import mujoco_py"

# bash ~/khoi/decision-transformer/setup.sh