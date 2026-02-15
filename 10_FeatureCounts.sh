#!/bin/bash
#SBATCH --job-name=feature
#SBATCH --output=/mnt/nfs/lobo/MCFONSECA-NFS/pedro.silvestre/Marta_nano/featureCountss_%A_%a.log
#SBATCH --array=0
#SBATCH --time=72:00:00
#SBATCH --nodes=1
#SBATCH --mem=120G
#SBATCH --cpus-per-task=20

bam_file=/mnt/nfs/lobo/MCFONSECA-NFS/pedro.silvestre/Marta_nano/samples/CusoA39_2_8/bam/CusoA39_2_8_sorted.bam

gtf="/mnt/nfs/lobo/MCFONSECA-NFS/pedro.silvestre/Marta_nano/spike_ins/gencodev44_SIRV_ERCC_longSIRV_multi-fasta_20210507.gtf"
gtf=/mnt/nfs/lobo/MCFONSECA-NFS/pedro.silvestre/Marta_nano/spike_ins/SIRV_ERCC_longSIRV_multi-fasta_20210507.gtf

apptainer exec /mnt/beegfs/apptainer/images/htstools_plus_latest.sif featureCounts \
  -T 10 \
  -L \
  -g transcript_id \
  -t exon \
  -M \
  --fraction \
  --largestOverlap \
  --maxMOp 60 \
  -s 0 \
  -a $gtf \
  -o /mnt/nfs/lobo/MCFONSECA-NFS/pedro.silvestre/Marta_nano/fc_isoform_counts.txt \
  $bam_file
