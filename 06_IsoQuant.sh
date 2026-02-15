scratch_path=/mnt/beegfs/scratch/MCFONSECA/pedro.silvestre/marta_nano
output_path=/mnt/nfs/lobo/MCFONSECA-NFS/pedro.silvestre/Marta_nano
script_name=Isoquant
script_number=06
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


samples=(${samples[@]})
sample="\${samples[\$SLURM_ARRAY_TASK_ID]}"


printf "[%s] Processing sample: %s\\n" "\$(date '+%Y-%m-%d %H:%M:%S')" "\$sample" >&2


# Paths

bam_path="$output_path/samples/\$sample/bam"
input_file="\$bam_path/\${sample}_sorted.filtered.bam"
scratch_out=$temp_path/isoquant_\${sample}
scratch_out=$output_path/samples/\$sample/isoquant_spikeins
label=\${sample}
ref_genome="/mnt/nfs/lobo/MCFONSECA-NFS/pedro.silvestre/reference/genome/unzipped/GRCh38.primary.genome.fa"
annotation="/mnt/beegfs/scratch/MCFONSECA/pedro.silvestre/marta_nano/gencode.v47.primary_assembly.annotation_nochr.db"
annotation="/mnt/beegfs/scratch/MCFONSECA/pedro.silvestre/marta_nano/gencode.v44.annotation.SIRV_ERCC_longSIRV_multi-fasta_20210507.gtf"
annotation="/mnt/nfs/lobo/MCFONSECA-NFS/pedro.silvestre/Marta_nano/spike_ins/gencodev44_SIRV_ERCC_longSIRV_multi-fasta_20210507.gtf"

source /mnt/nfs/lobo/MCFONSECA-NFS/pedro.silvestre/miniconda3/etc/profile.d/conda.sh

conda activate /mnt/nfs/lobo/MCFONSECA-NFS/pedro.silvestre/miniconda3/envs/isoquant



# Run IsoQuant
echo "Running IsoQuant with NanoPore data..."
srun isoquant.py \\
    --output "\$scratch_out" \\
    --data_type nanopore \\
    --reference "\$ref_genome" \\
    --genedb "\$annotation" \\
    --bam "\$input_file" \\
    --fl_data \\
    --labels "\$label" \\
    --sqanti_output \\
    --check_canonical \\
    --count_exons \\
    --threads "\$SLURM_CPUS_PER_TASK" \\
    --matching_strategy default \\
    --splice_correction_strategy default_ont \\
    --model_construction_strategy sensitive_ont \\
    --polya_requirement never \\
    --high_memory


printf "[%s] IsoQuant completed for sample: %s\\n" "\$(date '+%Y-%m-%d %H:%M:%S')" "\$sample"




EOL

