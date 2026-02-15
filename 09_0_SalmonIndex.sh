#!/bin/bash
#SBATCH --job-name=flair
#SBATCH --output=/mnt/beegfs/scratch/MCFONSECA/pedro.silvestre/marta_nano/output/logs/05_flair_%A_%a.log
#SBATCH --array=0-11%5
#SBATCH --time=72:00:00
#SBATCH --nodes=1
#SBATCH --mem=120G
#SBATCH --cpus-per-task=20


gtf="/mnt/nfs/lobo/MCFONSECA-NFS/pedro.silvestre/Marta_nano/spike_ins/gencodev44_SIRV_ERCC_longSIRV_multi-fasta_20210507.gtf"

salmon index -t transcripts.fasta -i salmon_index