#!/bin/bash
#SBATCH --job-name=spike
#SBATCH --output=/mnt/beegfs/scratch/MCFONSECA/pedro.silvestre/marta_nano/output/logs/08_spike_%A_%a.log
#SBATCH --array=0%5
#SBATCH --time=72:00:00
#SBATCH --nodes=1
#SBATCH --mem=120G
#SBATCH --cpus-per-task=20

# Define paths
samples_bam="/mnt/nfs/lobo/MCFONSECA-NFS/pedro.silvestre/Marta_nano/samples/*/bam/*_sorted.filtered.bam"
spike_fasta="/mnt/nfs/lobo/MCFONSECA-NFS/pedro.silvestre/Marta_nano/reference/spikein_sequences.fasta"
output_file="/mnt/nfs/lobo/MCFONSECA-NFS/pedro.silvestre/Marta_nano/spike_counts.tsv"
samtools_image="/mnt/beegfs/apptainer/images/mcfonsecalab_htstools_plus_latest.sif"
# Create header row
echo -e "Spike\t$(ls $samples_bam | sed 's#.*/##' | sed 's/_sorted.*.bam//' | tr '\n' '\t')" > $output_file

# Extract spike sequence names
spikes=$(grep ">" $spike_fasta | sed 's/>//')

# Loop through each spike and count occurrences in each sample
for spike in $spikes; do
    line="$spike"
    for bam in $samples_bam; do
        sample_name=$(basename $bam | sed 's/_sorted.*.bam//')
        count=$(srun apptainer exec $samtools_image samtools view $bam $spike | wc -l)
        line="$line\t$count"
        echo $sample
        echo $count
        echo $line
    done
    echo -e "$line" >> $output_file
done

echo "Counts saved in $output_file"
