
library("rtracklayer", "dplyr", "readr")
library(dplyr)
library(GenomicRanges)

gtf_spikeins <- import("/Users/pedrosilvestre/Desktop/NFS_Pedro/Marta_nano/spike_ins/SIRV_ERCC_longSIRV_multi-fasta_20210507.gtf")
spikeins_df <- as.data.frame(gtf_spikeins)


colnames(spikeins_df)[which(names(spikeins_df) == "exon_assignment")] <- "exon_number"

spikeins_df$exon_number <- sapply(strsplit(spikeins_df$exon_number, split = "_"), `[`, 2)


spikeins_df <- spikeins_df %>%
  mutate(gene_name = gene_id,
         exon_id = paste0(gene_id, ".", exon_number),
         gene_type = "spike-in")


# Create transcripts_df with calculated start and end
transcripts_df <- spikeins_df %>%
  group_by(seqnames, source, transcript_id, gene_id, strand) %>%
  summarize(start = min(start),
            end = max(end),
            .groups = "drop") %>%
  mutate(width = end - start + 1,  # Compute width for consistency
         type = "transcript",  # Define type as "transcript"
         score = NA,
         phase = NA,
         gene_biotype = NA,
         exon_number = NA,  # Transcripts do not have exon numbers
         gene_name = gene_id,
         exon_id = NA,  # No exon ID for transcripts
         gene_type = "spike-in")


Traceback (most recent call last):
  File "/opt/conda/envs/flair/lib/python3.10/site-packages/flair/ssCorrect.py", line 423, in <module>
  main()
File "/opt/conda/envs/flair/lib/python3.10/site-packages/flair/ssCorrect.py", line 331, in main
if gtf is not None: juncs, chromosomes, knownSS = gtfToSSBed(gtf, knownSS, printErr, printErrFname, verbose)
File "/opt/conda/envs/flair/lib/python3.10/site-packages/flair/ssCorrect.py", line 219, in gtfToSSBed
txn = re.search('transcript_id "([^\"]+)"', l).group(1)#
AttributeError: 'NoneType' object has no attribute 'group'


# Ensure columns match before merging
transcripts_df <- transcripts_df %>%
  select(colnames(spikeins_df))

# Append transcripts as new rows in spikeins_df
spikeins_df <- bind_rows(spikeins_df, transcripts_df)

# Check result
colnames(spikeins_df)


genes_df <- spikeins_df %>%
  group_by(seqnames, source, gene_id, strand) %>%
  summarize(start = min(start),
            end = max(end),
            .groups = "drop") %>%
  mutate(width = end - start + 1,  # Compute width
         type = "gene",  # Define type as "gene"
         score = NA,
         phase = NA,
         gene_biotype = NA,
         exon_number = NA,
         gene_name = gene_id,
         exon_id = NA,
         transcript_id = NA,
         gene_type = "spike-in")

# Ensure columns match before merging
genes_df <- genes_df %>%
  select(colnames(spikeins_df))

# Append genes as new rows
spikeins_df <- bind_rows(spikeins_df, genes_df)



gtf_gencode <- import("/Users/pedrosilvestre/Desktop/NFS_Pedro/reference/gencode/gencode.v44.annotation.gtf")

gencode_df <- as.data.frame(gtf_gencode)


missing_cols <- setdiff(names(gencode_df), names(spikeins_df))


                                                                                                                                                                                                                                                                                                                        # Add missing columns with NA values
spikeins_df[missing_cols] <- NA

merged_df <- bind_rows(gencode_df, spikeins_df)


# Define the correct column order for a GTF file
gtf_columns <- c("seqnames", "source", "type", "start", "end", "score", "strand", "phase", "attributes")


# Convert `merged_df` into a properly formatted GTF
merged_df <- merged_df %>%
  mutate(
    across(c(score, phase, transcript_id, transcript_support_level, havana_transcript), ~ifelse(is.na(.), ".", .)),
    # Create the GTF attributes column
    attributes = paste0(
      'gene_id ', gene_id, '; ',
      'gene_type ', gene_type, '; ',
      'gene_name ', gene_name, '; ',
      ifelse(!is.na(level), paste0('level ', as.numeric(level), '; '), ""),
      ifelse(!is.na(tag), paste0('tag ', tag, '; '), ""),
      ifelse(!is.na(transcript_id), paste0('transcript_id ', transcript_id, '; '), ""),
      ifelse(!is.na(transcript_type), paste0('transcript_type ', transcript_type, '; '), ""),
      ifelse(!is.na(transcript_name), paste0('transcript_name ', transcript_name, '; '), ""),
      ifelse(!is.na(transcript_support_level), paste0('transcript_support_level ', transcript_support_level, '; '), ""),
      ifelse(!is.na(havana_transcript), paste0('havana_transcript ', havana_transcript, '; '), ""),
      ifelse(!is.na(exon_number), paste0('exon_number ', as.numeric(exon_number), '; '), ""),
      ifelse(!is.na(exon_id), paste0('exon_id ', exon_id, '; '), ""),
      ifelse(!is.na(hgnc_id), paste0('hgnc_id ', hgnc_id, '; '), ""),
      ifelse(!is.na(havana_gene), paste0('havana_gene ', havana_gene, '; '), ""),
      ifelse(!is.na(ont), paste0('ont ', ont, '; '), ""),
      ifelse(!is.na(protein_id), paste0('protein_id ', protein_id, '; '), ""),
      ifelse(!is.na(ccdsid), paste0('ccdsid ', ccdsid, '; '), ""),
      ifelse(!is.na(artif_dupl), paste0('artif_dupl ', artif_dupl, '; '), "")
    )
  ) %>%
  dplyr::select(all_of(gtf_columns))  # Ensure correct column order

library(readr)
# Save as a GTF file (tab-separated, without row numbers)
write_tsv(merged_df, "/Users/pedrosilvestre/Desktop/NFS_Pedro/Marta_nano/spike_ins/trans_gencodev44_SIRV_ERCC_longSIRV_multi-fasta_20210507.gtf", col_names = FALSE, quote = "none")



gr <- GRanges(
  seqnames = merged_df$seqnames,
  ranges = IRanges(start = merged_df$start, end = merged_df$end),
  strand = merged_df$strand,
  source = merged_df$source,
  type = merged_df$type,  # This corresponds to the GTF feature column
  score = merged_df$score,
  phase = merged_df$phase  # This corresponds to the frame column
)


# Add metadata columns (GTF attributes)
mcols(gr) <- merged_df %>%
  dplyr::select(-seqnames, -start, -end, -strand) 

export(gr, "/Users/pedrosilvestre/Desktop/NFS_Pedro/Marta_nano/spike_ins/trans_gencodev44_SIRV_ERCC_longSIRV_multi-fasta_20210507.gtf", format = "gtf")




gtf_gencode_sirv <- import("/Users/pedrosilvestre/Desktop/NFS_Pedro/Marta_nano/spike_ins/trans_gencodev44_SIRV_ERCC_longSIRV_multi-fasta_20210507.gtf")
gencodesirv_df <- as.data.frame(gtf_gencode_sirv)

