scratch_path=/mnt/beegfs/scratch/MCFONSECA/pedro.silvestre/marta_nano
output_path=/mnt/nfs/lobo/MCFONSECA-NFS/pedro.silvestre/Marta_nano
script_name=QualityControl
script_number=01
mem=240G
cpus_per_task=40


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

mkdir -p $output_path/samples
mkdir -p $output_path/samples/\$sample

summary_file="$fastq_path/\$sample/*/sequencing_summary*.txt"
echo \$summary_file
pyco_image=/mnt/beegfs/apptainer/images/pycoqc_latest.sif

apptainer exec \$pyco_image pycoQC -f \$summary_file -o $output_path/samples/\$sample/sequencing_summary.html



EOL