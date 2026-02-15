scratch_path=/mnt/beegfs/scratch/MCFONSECA/pedro.silvestre/marta_nano
output_path=/mnt/nfs/lobo/MCFONSECA-NFS/pedro.silvestre/Marta_nano
script_name=Flagstat
script_number=04
mem=120G
cpus_per_task=20


samples=(
    CusoA39_1_4
    CusoA39_CHX_2_11
    Cuso_1_1
    CusoA39_2_8
    CusoA39_CHX_3_12
    Cuso_CHX_1_7 
    CusoA39_3_9
    CusoWT_2_2
    Cuso_CHX_2_5 
    CusoA39_CHX_1_10
    CusoWT_3_3
    Cuso_CHX_3_6
)

total_arrays=$(( ${#samples[@]} - 1 ))

fastq_path=/mnt/nfs/mcfonseca/GeneArchive/rawData/beatriz_silva/nanopore/2023121300000071

minimap_image=/mnt/beegfs/apptainer/images/minimap2_2.22-1.sif
samtools_image="/mnt/beegfs/apptainer/images/mcfonsecalab_htstools_plus_latest.sif"
GENOME="$output_path/reference/hg38_spikeins.fasta"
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

samples="${samples[@]}"

IFS=' ' read -r -a INPUTS <<< "\$samples"

sample="\${INPUTS[\$SLURM_ARRAY_TASK_ID]}"

echo "sample: \$sample"

echo "Processing sample: \$sample"

# Paths

stats_path="$output_path/samples/\$sample/stats"
bam_path="$output_path/samples/\$sample/bam"
input_bam_file="\$bam_path/\${sample}_sorted.filtered.bam"
stats_file="\$stats_path/\${sample}_sorted.filtered.stats"

mkdir -p "\$stats_path"


samtools_image=$samtools_image

# checks the stats of each bam file


#not filtered
srun apptainer exec "\$samtools_image" samtools flagstat "\$bam_path/\${sample}_sorted.bam" > "\$stats_path/\${sample}_sorted.stats"

# for the filtered
srun apptainer exec "\$samtools_image" samtools flagstat "\$input_bam_file" > "\$stats_file"


# Cleanup
echo "Sample \$sample processing completed. "



EOL




