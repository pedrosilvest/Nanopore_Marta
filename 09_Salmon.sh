#Setup paths
scratch_path=/mnt/beegfs/scratch/MCFONSECA/pedro.silvestre/marta_nano
output_path=/mnt/nfs/lobo/MCFONSECA-NFS/pedro.silvestre/Marta_nano
script_name=Salmon
script_number=09
mem=240G
cpus_per_task=40

# IMAGES

salmon_image=/mnt/beegfs/apptainer/images/mcfonsecalab_rna_quantification.sif

GENOME="/mnt/nfs/lobo/MCFONSECA-NFS/pedro.silvestre/reference/genome/GRCh38.primary.genome.fa.gz"

#create folders
logs_path=$scratch_path/output/logs
scripts_path=$scratch_path/scripts
temp_path=$scratch_path/temp

#mkdir -p $output_path
mkdir -p $logs_path
mkdir -p $scripts_path
mkdir -p $temp_path


total_arrays=$(find $output_path/*/trim -type f -name "*R1*fq.gz" | wc -l)
total_arrays=$((total_arrays - 1))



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


GENOME=$GENOME
gtf="/mnt/nfs/lobo/MCFONSECA-NFS/pedro.silvestre/Marta_nano/spike_ins/gencodev44_SIRV_ERCC_longSIRV_multi-fasta_20210507.gtf"

file_path=$(find $output_path/samples/*/fastq_pass -type f -name "*all.fastq.gz")

IFS=$'\r\n' GLOBIGNORE='*' command eval 'INPUTS=($(echo "$file_path"))'

INPUT="${INPUTS[$SLURM_ARRAY_TASK_ID]}"

echo "Input file: $INPUT"

sample=$(basename "$INPUT" | cut -d "_" -f 1-2)
full_name=$(basename "$INPUT" | awk -F '_R1' '{print $1}')

# Create a directory for the sample in a temporary folder with job ID
temp_output="$temp_path/${sample}_salmon_${SLURM_JOB_ID}"
mkdir -p "$temp_output"

salmon_image=$salmon_image

apptainer exec $salmon_image salmon quant \
    -i /mnt/nfs/lobo/MCFONSECA-NFS/mcfonseca/shared/genomes/human/hg38/salmon/gencode_v44 \
    -l A \
    -r $INPUT \  # Single-end mode
    --seqBias --gcBias --validateMappings \
    -o $temp_output



salmon_dir=$output_path/\$sample/salmon/

mkdir -p \$salmon_dir

mv \$temp_output/* \$salmon_dir
rm -rf "\$temp_output"




EOL

