#!/bin/bash
#SBATCH --job-name=flair
#SBATCH --output=/mnt/beegfs/scratch/MCFONSECA/pedro.silvestre/marta_nano/output/logs/05_flair_%A_%a.log
#SBATCH --array=0-11%5
#SBATCH --time=72:00:00
#SBATCH --nodes=1
#SBATCH --mem=120G
#SBATCH --cpus-per-task=20

# Define the base sample directory
sample_base="/mnt/nfs/lobo/MCFONSECA-NFS/pedro.silvestre/Marta_nano/samples/"

# Get all sample directories into an array
samples=($(find "$sample_base" -mindepth 1 -maxdepth 1 -type d | sort))

# Get the sample directory for the current array task
current_sample="${samples[$SLURM_ARRAY_TASK_ID]}"

# Validate current sample directory
if [ ! -d "$current_sample" ]; then
    echo "Error: Sample directory not found: $current_sample"
    exit 1
fi

sample_name=$(basename "$current_sample")
# Derive file paths
file_path="${current_sample}/bam/${sample_name}_sorted.filtered.bam"
fastq_path="${current_sample}/fastq_pass/${sample_name}_all.fastq.gz"

# Validate file paths
if [ ! -f "$file_path" ]; then
    echo "Error: BAM file not found: $file_path"
    exit 1
fi

if [ ! -f "$fastq_path" ]; then
    echo "Error: FASTQ file not found: $fastq_path"
    exit 1
fi

# Define tool paths
BCFTOOLS="/mnt/beegfs/apptainer/images/mcfonsecalab_variantutils_latest.sif"
FLAIR="/mnt/beegfs/apptainer/images/flair.sif"

# Define constants
genome_fasta="/mnt/nfs/lobo/MCFONSECA-NFS/pedro.silvestre/reference/genome/unzipped/GRCh38.primary.genome.fa"
gtf="/mnt/nfs/lobo/MCFONSECA-NFS/pedro.silvestre/reference/gencode/gencode.v44.annotation.gtf"
gtf="/mnt/nfs/lobo/MCFONSECA-NFS/pedro.silvestre/Marta_nano/spike_ins/trans_gencodev44_SIRV_ERCC_longSIRV_multi-fasta_20210507.gtf"
#gtf=/mnt/nfs/lobo/MCFONSECA-NFS/pedro.silvestre/Marta_nano/spike_ins/gencode.v44.annotation.SIRV_ERCC_longSIRV_multi-fasta_20210507.gtf
#gtf=/mnt/nfs/lobo/MCFONSECA-NFS/pedro.silvestre/Marta_nano/spike_ins/SIRV_ERCC_longSIRV_multi-fasta_20210507.gtf

# Validate genome files
if [ ! -f "$genome_fasta" ]; then
    echo "Error: Genome FASTA file not found: $genome_fasta"
    exit 1
fi

if [ ! -f "$gtf" ]; then
    echo "Error: GTF file not found: $gtf"
    exit 1
fi

# Prepare output directory
out_dir="${current_sample}/flair_spikeins"
mkdir -p "$out_dir"

# Define base name and bed12 path
base_name=$(basename "$file_path" .bam)
bed12="${out_dir}/${base_name}.bed12"

# Convert BAM to BED12
echo "Bam2Bed12 starting:"
apptainer exec "$BCFTOOLS" bedtools bamtobed -i "$file_path" -bed12 > "$bed12"

# Run FLAIR correct
echo "Correct starting:"
apptainer exec "$FLAIR" flair correct -q "$bed12" -f "$gtf" -g "$genome_fasta" -o "$out_dir/$base_name"





# Run FLAIR collapse
echo "Collapse starting:"
apptainer exec "$FLAIR" flair collapse \
    --gtf $gtf \
    -g "$genome_fasta" \
    -q "$out_dir/${base_name}_all_corrected.bed" \
    -r "$fastq_path" \
    -o "$out_dir/$base_name" \
    --stringent --check_splice --generate_map --annotation_reliant generate



# Extract and process the sample name
sample_name=$(basename "$current_sample")
formatted_sample_name=$(echo "$sample_name" | tr '_' '.')  # Replace underscores with dots

unzipped_fastq_path="${fastq_path%.gz}"  # Remove the .gz extension
gunzip -c "$fastq_path" > "$unzipped_fastq_path"

# Create manifest.tsv
manifest_file="$out_dir/manifest.tsv"
#echo -e "${formatted_sample_name}\tcondition1\tbatch1\t$unzipped_fastq_path" > "$manifest_file"

echo -e "${formatted_sample_name}\tcondition1\tbatch1\t$fastq_path" > "$manifest_file"


echo "Quantify starting:"
# Run FLAIR quantify
#apptainer exec "$FLAIR" flair quantify -r "$manifest_file" -i "$unzipped_fastq_path" -o "$out_dir/$base_name"
apptainer exec "$FLAIR" flair quantify -r "$manifest_file" -i "$fastq_path" -o "$out_dir/$base_name"