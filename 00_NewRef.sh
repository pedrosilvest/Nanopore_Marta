scratch_path=/mnt/beegfs/scratch/MCFONSECA/pedro.silvestre/marta_nano
output_path=/mnt/nfs/lobo/MCFONSECA-NFS/pedro.silvestre/Marta_nano
script_name=NewRef_SpikeIn
script_number=00
mem=240G
cpus_per_task=40


total_arrays=0

GENOME="/mnt/nfs/lobo/MCFONSECA-NFS/pedro.silvestre/reference/genome/unzipped/GRCh38.primary.genome.fa"

spike_ins_fq=(
    /mnt/nfs/lobo/MCFONSECA-NFS/pedro.silvestre/Marta_nano/spike_ins/SIRV_ERCC_longSIRV_multi-fasta_20210507.fasta
)

spike_ins_gtf=/mnt/nfs/lobo/MCFONSECA-NFS/pedro.silvestre/Marta_nano/spike_ins/SIRV_ERCC_longSIRV_multi-fasta_20210507.gtf

gencode_gtf=/mnt/nfs/lobo/MCFONSECA-NFS/pedro.silvestre/reference/gencode/gencode.v44.annotation.gtf

final_gtf=/mnt/nfs/lobo/MCFONSECA-NFS/pedro.silvestre/Marta_nano/spike_ins/gencode.v44.annotation.SIRV_ERCC_longSIRV_multi-fasta_20210507.gtf

minimap_image=/mnt/beegfs/apptainer/images/minimap2_2.22-1.sif
samtools_image="/mnt/beegfs/apptainer/images/mcfonsecalab_htstools_plus_latest.sif"

#create folders
mkdir -p $scratch_path
logs_path=$scratch_path/output/logs
scripts_path=$scratch_path/scripts
temp_path=$scratch_path/temp

#mkdir -p $output_path
mkdir -p $logs_path
mkdir -p $scripts_path
mkdir -p $temp_path




setup_sbatch="$scripts_path/${script_number}_${script_name}.sbatch"

echo "Creating scripts... $setup_sbatch"
cat >"$setup_sbatch" <<EOL
#!/bin/bash
#SBATCH --job-name=$script_name
#SBATCH --output=$logs_path/${script_number}_${script_name}_%A_%a.out
#SBATCH --array=0-$total_arrays%5
#SBATCH --time=72:00:00
#SBATCH --nodes=1
#SBATCH --mem=$mem
#SBATCH --cpus-per-task=$cpus_per_task


minimap_image=$minimap_image
genome=$GENOME
samtools_image=$samtools_image

mkdir -p $output_path/reference

cat ${spike_ins_fq[@]} > $output_path/reference/spikein_sequences.fasta
cat \$genome $output_path/reference/spikein_sequences.fasta > $output_path/reference/hg38_spikeins.fasta


cat $spike_ins_gtf $gencode_gtf > $final_gtf



srun apptainer exec \$minimap_image minimap2 -d $output_path/reference/hg38_spikeins.fasta.mmi $output_path/reference/hg38_spikeins.fasta

srun apptainer exec \$samtools_image samtools faidx $output_path/reference/hg38_spikeins.fasta

#output_path=/mnt/nfs/lobo/MCFONSECA-NFS/pedro.silvestre/Marta_nano
#awk '/^>/ {print; next} {print gensub(/(.{1,60})/, "\\1\n", "g")}' $output_path/reference/hg38_spikeins.fasta > $output_path/reference/fixed_hg38_spikeins.fasta

EOL