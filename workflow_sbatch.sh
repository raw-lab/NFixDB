#!/bin/bash

#SBATCH --partition=Orion
#SBATCH --job-name=NFixDB-GTDB_v232
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=1
#SBATCH --cpus-per-task=48
#SBATCH --mem=0
#SBATCH --time=10-0
#SBATCH -o slurm-%x-%j.out
#SBATCH --mail-type=END,FAIL,REQUEUE

#############
# README
# 
# Requirements:
# mafft
# hmmer
# barrnap
# biopython
# pandas
# 
# Description:
# This SLURM script runs every step of the 
# NFixDB workflow on a cluster environment.
# 
# Running:
# command: sbatch nfixdb-workflow.sh
# The SBATCH settings above will need to be
# modified for your environment.
# The dependencies will need to be loaded through
# a server module or an Anaconda environment.
# 
# Before running, make sure that the GTDB_PATH
# and GTDB_FNA point to a valid path containing
# the protein and nucleotide reference files from
# GTDB, respectively.

if [ -z "$SLURM_CPUS_ON_NODE" ]
then
	SLURM_JOBID=0
	SLURM_JOB_NAME=NFixDB-Workflow
	SLURM_JOB_NODELIST=$(hostname)
	SLURM_NTASKS=1
	SLURM_NNODES=1
	SLURM_CPUS_ON_NODE=10
	SLURM_CPUS_PER_TASK=1
	SLURM_SUBMIT_DIR=$(pwd)
fi

echo "====================================================="
echo "Start Time  : $(date)"
echo "Submit Dir  : $SLURM_SUBMIT_DIR"
echo "Job ID/Name : $SLURM_JOBID / $SLURM_JOB_NAME"
echo "Node List   : $SLURM_JOB_NODELIST"
echo "Num Tasks   : $SLURM_NTASKS total [$SLURM_NNODES nodes @ $SLURM_CPUS_ON_NODE CPUs/node With $SLURM_CPUS_PER_TASK CPUs/task]"
echo "======================================================"
echo ""

SECONDS=0

#module load anaconda3
eval "$(conda shell.bash hook)"
conda activate NFixDB

CPUS=$SLURM_CPUS_PER_TASK

export PYTHONUNBUFFERED=1

GTDB_PATH="/projects/raw_lab/databases/GTDB/v232"

HMMS="/projects/raw_lab/databases/MetaCerberus/"
SEEDS="data/seeds/initial"
RESULTS=/scratch/jlfiguer/results/NFixDb/$SLURM_JOB_NAME
LOG=$RESULTS/log

mkdir -p $RESULTS
mkdir -p $LOG

echo "======================================================"
echo "Running NFixDB Workflow"
echo "$(date)"
echo "======================================================"

command time nfixdb-workflow.py --seeds $SEEDS --gtdb $GTDB_PATH --hmm-db $HMMS --output $RESULTS --threads $CPUS


echo ""
echo "======================================================"
echo "End Time   : $(date)"
echo "Run Time   : $SECONDS seconds"
echo "======================================================"
echo ""

