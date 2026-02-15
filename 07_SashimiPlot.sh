scratch_path=/mnt/beegfs/scratch/MCFONSECA/pedro.silvestre/marta_nano
output_path=/mnt/nfs/lobo/MCFONSECA-NFS/pedro.silvestre/Marta_nano
script_name=Sashimi
script_number=07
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
total_arrays=0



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


BAM_1=/mnt/nfs/lobo/MCFONSECA-NFS/pedro.silvestre/Marta_nano/samples/CusoA39_1_4/bam/CusoA39_1_4_sorted.bam
BAM_2=/mnt/nfs/lobo/MCFONSECA-NFS/pedro.silvestre/Marta_nano/samples/CusoA39_2_8/bam/CusoA39_2_8_sorted.bam

annotation=/mnt/nfs/lobo/MCFONSECA-NFS/pedro.silvestre/reference/gencode/gencode.v44.primary_assembly.annotation.gff3

out_dir=$output_path/sashimi_plots/MYBPC3
mkdir -p \$out_dir

apptainer exec /mnt/beegfs/apptainer/images/mcfonsecalab_rmats_latest.sif rmats2sashimiplot \\
    --b1 \$BAM_1 \\
    --b2 \$BAM_2 \\
    --l1 "Group1" \\
    --l2 "Group2" \\
    -c "chr11:-:47345117:47350541:\$annotation" \\
    --exon_s 1 \\
    --intron_s 10 \\
    -o \$out_dir

#47350541-47345117

printf "[%s] IsoQuant completed for sample: %s\\n" "\$(date '+%Y-%m-%d %H:%M:%S')" "\$sample"




EOL


#{chromosome}:{strand}:{start}:{end}:{/path/to/gff3}

#rmats2sashimiplot --b1 ./rmats2sashimiplot_test_data/sample_1_replicate_1.bam,./rmats2sashimiplot_test_data/sample_1_replicate_2.bam,./rmats2sashimiplot_test_data/sample_1_replicate_3.bam \
#    --b2 ./rmats2sashimiplot_test_data/sample_2_replicate_1.bam,./rmats2sashimiplot_test_data/sample_2_replicate_2.bam,./rmats2sashimiplot_test_data/sample_2_replicate_3.bam \
#    -c chr16:+:9000:25000:./rmats2sashimiplot_test_data/annotation.gff3 \
#    --l1 SampleOne \
#    --l2 SampleTwo \
#    --exon_s 1 \
#    --intron_s 5 \
#    -o test_coordinate_output