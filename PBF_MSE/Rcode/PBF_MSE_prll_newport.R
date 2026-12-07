#North Pacific Bluefin tuna MSE code

#this runs the PBF MSE framework for 21 years for the specified iteration
#iterations differ in their recruitment deviations and random implementation errors
#with an assessment every three years

#clean up the workspace
rm(list=ls())

#source all the packages needed
library(foreach)
library(doParallel)
library(r4ss)
library(Rcpp)
library(dplyr)
library(reshape2)
library(tidyverse)

#Specify path of parent directory
pdir = "I:/PBF_MSE/"
#pdir = "C:/Users/desiree.tommasi/Documents/Bluefin/Github/s1720/PBF_MSE/"
#set working directory to where all functions needed are stored
setwd(paste(pdir,"Rcode/R_funs", sep = ""))

#Specify the path of conditioned initial OM
sdir = "I:/PBF_MSE/Condition/"
#sdir = "C:/Users/desiree.tommasi/Documents/Bluefin/Github/s1720/PBF_MSE/Condition/"

#source all the functions
file.sources = list.files()
sapply(file.sources,source,.GlobalEnv)

#specify the frequency of assessments in years
tasmt = 2

#we are projecting 24 years into the future
#we assume the assessment occurs every 3 years, so there are 10 assessment time steps 
#below we specify when those happen in the 24 years time series as first management action really occurs three years into the simulation
asmt_t = seq(2, 23, by=tasmt)

#import needed files
#catch ratios by fleet and season for each of the fleet groups obtained by running the bluefin_om_base.R code 
ciom= read.csv(paste(pdir,"ciom.csv", sep = ""))
ciom25= read.csv(paste(pdir,"ciom25.csv", sep = ""))
#import minimum TAc for hcr 8 , which is set by the cmm
cmin8= read.csv(paste(pdir,"cmin8.csv", sep = ""))

#Set the scenario
scnnum = 6

is_qcreep = FALSE # Reference set
is_hi_discard = FALSE # Reference set
is_recindex = FALSE # Reference set
is_totbio = FALSE # Reference set
is_newerr = FALSE #no change in error of recruitment index
is_yrtm = FALSE #use year before terminal
nerr = 0.2 #recruitment index error of base
is_excir = FALSE #no exceptional circumstances
is_100 = FALSE

#NOTE: Must specify scnnum for q creep conditioning
if(scnnum==101){
  is_qcreep = TRUE
}
#NOTE: Must specify scnnum for run with rec index
if(scnnum==100|scnnum==200|scnnum==500){
  is_recindex = TRUE
}

if(scnnum==300|scnnum==500){
  is_totbio = TRUE
}

if(scnnum==400){
  is_newerr = TRUE
  nerr = 0.05
}


#read selectivity deviations
#sdev= read.csv(paste(pdir,"sdev1720.csv", sep = ""))
#sdev= read.csv(paste(pdir,"sdev1722.csv", sep = ""))
#sdev= read.csv(paste(pdir,"sdev1522.csv", sep = ""))
sdev= read.csv(paste0(pdir,"sdev1522",scnnum,".csv"))

#Calculate the numbers of cores 
no_cores = detectCores() - 92

#Set the harvest strategy (i.e. the hcr shape)
hsnum = 1

if(hsnum==5|hsnum==6){
  is_hi_discard = TRUE
}

#Set the HCR
hcrnum= 17


#Initiate cluster
cl= makeCluster(no_cores)
registerDoParallel(cl)

#Run the MSE code for specified number of iterations
#Bthr is the SSB based biomass reference point. It represents the fraction of unfished SSB
#Blim is the limit reference point representing the fraction of unfished SSB
#Note that the F based TRP is specified already in the forecast file 
#the output is already saved as the code runs in the respective folders
#main output to then compute performance metrics is the outlist.text file created for each iteration
foreach(itr = 1:100, .packages = c('r4ss','dplyr','reshape2','tidyverse')) %dopar% { PBF_MSE_hs1_for_sam24_ncmm(hsnum,hcrnum,scnnum,itr, Bthr = 0.20, Blim = 0.077,sa=1,Fmin=0.43,lag=1,obse=3,aspm="aspmr-f1f3",yfor=c(2015:2022),tacl=25,is_qcreep=is_qcreep,is_hi_discard=is_hi_discard,is_recindex=is_recindex, is_totbio=is_totbio, is_newerr=is_newerr, nerr=nerr, is_yrtm=is_yrtm,is_excir=is_excir, is_100=is_100)}

#terminate cluster
stopCluster(cl)

##################RUN THE 70:30 HCR####################################

#Set the harvest strategy (i.e. the hcr shape)
hsnum = 6

if(hsnum==5|hsnum==6){
  is_hi_discard = TRUE
}

#Initiate cluster
cl= makeCluster(no_cores)
registerDoParallel(cl)

#Run the MSE code for specified number of iterations
#Bthr is the SSB based biomass reference point. It represents the fraction of unfished SSB
#Blim is the limit reference point representing the fraction of unfished SSB
#Note that the F based TRP is specified already in the forecast file 
#the output is already saved as the code runs in the respective folders
#main output to then compute performance metrics is the outlist.text file created for each iteration
foreach(itr = 1:100, .packages = c('r4ss','dplyr','reshape2','tidyverse')) %dopar% { PBF_MSE_hs1_for_sam24_ncmm(hsnum,hcrnum,scnnum,itr, Bthr = 0.20, Blim = 0.077,sa=1,Fmin=0.43,lag=1,obse=3,aspm="aspmr-f1f3",yfor=c(2015:2022),tacl=25,is_qcreep=is_qcreep,is_hi_discard=is_hi_discard,is_recindex=is_recindex, is_totbio=is_totbio, is_newerr=is_newerr, nerr=nerr, is_yrtm=is_yrtm,is_excir=is_excir, is_100=is_100)}

#terminate cluster
stopCluster(cl)

##################---------------------------------------------------------RUN ANOTHER OM SCENARIO---------------------------------------------------------####################################
#Set the scenario
scnnum = 3

is_qcreep = FALSE # Reference set
is_hi_discard = FALSE # Reference set
is_recindex = FALSE # Reference set
is_totbio = FALSE # Reference set
is_newerr = FALSE #no change in error of recruitment index
is_yrtm = FALSE #use year before terminal
nerr = 0.2 #recruitment index error of base
is_excir = FALSE #no exceptional circumstances
is_100 = FALSE

#NOTE: Must specify scnnum for q creep conditioning
if(scnnum==101){
  is_qcreep = TRUE
}
#NOTE: Must specify scnnum for run with rec index
if(scnnum==100|scnnum==200|scnnum==500){
  is_recindex = TRUE
}

if(scnnum==300|scnnum==500){
  is_totbio = TRUE
}

if(scnnum==400){
  is_newerr = TRUE
  nerr = 0.05
}

#Set the harvest strategy (i.e. the hcr shape)
hsnum = 2

if(hsnum==5|hsnum==6){
  is_hi_discard = TRUE
}

#Initiate cluster
cl= makeCluster(no_cores)
registerDoParallel(cl)

#Run the MSE code for specified number of iterations
#Bthr is the SSB based biomass reference point. It represents the fraction of unfished SSB
#Blim is the limit reference point representing the fraction of unfished SSB
#Note that the F based TRP is specified already in the forecast file 
#the output is already saved as the code runs in the respective folders
#main output to then compute performance metrics is the outlist.text file created for each iteration
foreach(itr = 1:100, .packages = c('r4ss','dplyr','reshape2','tidyverse')) %dopar% { PBF_MSE_hs1_for_sam24_ncmm(hsnum,hcrnum,scnnum,itr, Bthr = 0.20, Blim = 0.077,sa=1,Fmin=0.43,lag=1,obse=3,aspm="aspmr-f1f3",yfor=c(2015:2022),tacl=25,is_qcreep=is_qcreep,is_hi_discard=is_hi_discard,is_recindex=is_recindex, is_totbio=is_totbio, is_newerr=is_newerr, nerr=nerr, is_yrtm=is_yrtm,is_excir=is_excir, is_100=is_100)}

#terminate cluster
stopCluster(cl)

##################RUN ANOTHER SCENARIO####################################
#Set the scenario
scnnum = 4

is_qcreep = FALSE # Reference set
is_hi_discard = FALSE # Reference set
is_recindex = FALSE # Reference set
is_totbio = FALSE # Reference set
is_newerr = FALSE #no change in error of recruitment index
is_yrtm = FALSE #use year before terminal
nerr = 0.2 #recruitment index error of base
is_excir = FALSE #no exceptional circumstances
is_100 = FALSE

#NOTE: Must specify scnnum for q creep conditioning
if(scnnum==101){
  is_qcreep = TRUE
}
#NOTE: Must specify scnnum for run with rec index
if(scnnum==100|scnnum==200|scnnum==500){
  is_recindex = TRUE
}

if(scnnum==300|scnnum==500){
  is_totbio = TRUE
}

if(scnnum==400){
  is_newerr = TRUE
  nerr = 0.05
}

#Set the harvest strategy (i.e. the hcr shape)
hsnum = 2

if(hsnum==5|hsnum==6){
  is_hi_discard = TRUE
}

#Initiate cluster
cl= makeCluster(no_cores)
registerDoParallel(cl)

#Run the MSE code for specified number of iterations
#Bthr is the SSB based biomass reference point. It represents the fraction of unfished SSB
#Blim is the limit reference point representing the fraction of unfished SSB
#Note that the F based TRP is specified already in the forecast file 
#the output is already saved as the code runs in the respective folders
#main output to then compute performance metrics is the outlist.text file created for each iteration
foreach(itr = 1:100, .packages = c('r4ss','dplyr','reshape2','tidyverse')) %dopar% { PBF_MSE_hs1_for_sam24_ncmm(hsnum,hcrnum,scnnum,itr, Bthr = 0.20, Blim = 0.077,sa=1,Fmin=0.43,lag=1,obse=3,aspm="aspmr-f1f3",yfor=c(2015:2022),tacl=25,is_qcreep=is_qcreep,is_hi_discard=is_hi_discard,is_recindex=is_recindex, is_totbio=is_totbio, is_newerr=is_newerr, nerr=nerr, is_yrtm=is_yrtm,is_excir=is_excir, is_100=is_100)}

#terminate cluster
stopCluster(cl)

##################---------------------------------------------------------RUN ANOTHER OM SCENARIO---------------------------------------------------------####################################
#Set the scenario
scnnum = 5

is_qcreep = FALSE # Reference set
is_hi_discard = FALSE # Reference set
is_recindex = FALSE # Reference set
is_totbio = FALSE # Reference set
is_newerr = FALSE #no change in error of recruitment index
is_yrtm = FALSE #use year before terminal
nerr = 0.2 #recruitment index error of base
is_excir = FALSE #no exceptional circumstances
is_100 = FALSE

#NOTE: Must specify scnnum for q creep conditioning
if(scnnum==101){
  is_qcreep = TRUE
}
#NOTE: Must specify scnnum for run with rec index
if(scnnum==100|scnnum==200|scnnum==500){
  is_recindex = TRUE
}

if(scnnum==300|scnnum==500){
  is_totbio = TRUE
}

if(scnnum==400){
  is_newerr = TRUE
  nerr = 0.05
}

#Set the harvest strategy (i.e. the hcr shape)
hsnum = 2

if(hsnum==5|hsnum==6){
  is_hi_discard = TRUE
}

#Initiate cluster
cl= makeCluster(no_cores)
registerDoParallel(cl)

#Run the MSE code for specified number of iterations
#Bthr is the SSB based biomass reference point. It represents the fraction of unfished SSB
#Blim is the limit reference point representing the fraction of unfished SSB
#Note that the F based TRP is specified already in the forecast file 
#the output is already saved as the code runs in the respective folders
#main output to then compute performance metrics is the outlist.text file created for each iteration
foreach(itr = 1:100, .packages = c('r4ss','dplyr','reshape2','tidyverse')) %dopar% { PBF_MSE_hs1_for_sam24_ncmm(hsnum,hcrnum,scnnum,itr, Bthr = 0.20, Blim = 0.077,sa=1,Fmin=0.43,lag=1,obse=3,aspm="aspmr-f1f3",yfor=c(2015:2022),tacl=25,is_qcreep=is_qcreep,is_hi_discard=is_hi_discard,is_recindex=is_recindex, is_totbio=is_totbio, is_newerr=is_newerr, nerr=nerr, is_yrtm=is_yrtm,is_excir=is_excir, is_100=is_100)}

#terminate cluster
stopCluster(cl)

##################RUN ANOTHER SCENARIO####################################
#Set the scenario
scnnum = 6

is_qcreep = FALSE # Reference set
is_hi_discard = FALSE # Reference set
is_recindex = FALSE # Reference set
is_totbio = FALSE # Reference set
is_newerr = FALSE #no change in error of recruitment index
is_yrtm = FALSE #use year before terminal
nerr = 0.2 #recruitment index error of base
is_excir = FALSE #no exceptional circumstances
is_100 = FALSE

#NOTE: Must specify scnnum for q creep conditioning
if(scnnum==101){
  is_qcreep = TRUE
}
#NOTE: Must specify scnnum for run with rec index
if(scnnum==100|scnnum==200|scnnum==500){
  is_recindex = TRUE
}

if(scnnum==300|scnnum==500){
  is_totbio = TRUE
}

if(scnnum==400){
  is_newerr = TRUE
  nerr = 0.05
}

#Set the harvest strategy (i.e. the hcr shape)
hsnum = 2

if(hsnum==5|hsnum==6){
  is_hi_discard = TRUE
}

#Initiate cluster
cl= makeCluster(no_cores)
registerDoParallel(cl)

#Run the MSE code for specified number of iterations
#Bthr is the SSB based biomass reference point. It represents the fraction of unfished SSB
#Blim is the limit reference point representing the fraction of unfished SSB
#Note that the F based TRP is specified already in the forecast file 
#the output is already saved as the code runs in the respective folders
#main output to then compute performance metrics is the outlist.text file created for each iteration
foreach(itr = 1:100, .packages = c('r4ss','dplyr','reshape2','tidyverse')) %dopar% { PBF_MSE_hs1_for_sam24_ncmm(hsnum,hcrnum,scnnum,itr, Bthr = 0.20, Blim = 0.077,sa=1,Fmin=0.43,lag=1,obse=3,aspm="aspmr-f1f3",yfor=c(2015:2022),tacl=25,is_qcreep=is_qcreep,is_hi_discard=is_hi_discard,is_recindex=is_recindex, is_totbio=is_totbio, is_newerr=is_newerr, nerr=nerr, is_yrtm=is_yrtm,is_excir=is_excir, is_100=is_100)}

#terminate cluster
stopCluster(cl)

##################---------------------------------------------------------RUN ANOTHER OM SCENARIO---------------------------------------------------------####################################
#Set the scenario
scnnum = 7

is_qcreep = FALSE # Reference set
is_hi_discard = FALSE # Reference set
is_recindex = FALSE # Reference set
is_totbio = FALSE # Reference set
is_newerr = FALSE #no change in error of recruitment index
is_yrtm = FALSE #use year before terminal
nerr = 0.2 #recruitment index error of base
is_excir = FALSE #no exceptional circumstances
is_100 = FALSE

#NOTE: Must specify scnnum for q creep conditioning
if(scnnum==101){
  is_qcreep = TRUE
}
#NOTE: Must specify scnnum for run with rec index
if(scnnum==100|scnnum==200|scnnum==500){
  is_recindex = TRUE
}

if(scnnum==300|scnnum==500){
  is_totbio = TRUE
}

if(scnnum==400){
  is_newerr = TRUE
  nerr = 0.05
}

#Set the harvest strategy (i.e. the hcr shape)
hsnum = 2

if(hsnum==5|hsnum==6){
  is_hi_discard = TRUE
}

#Initiate cluster
cl= makeCluster(no_cores)
registerDoParallel(cl)

#Run the MSE code for specified number of iterations
#Bthr is the SSB based biomass reference point. It represents the fraction of unfished SSB
#Blim is the limit reference point representing the fraction of unfished SSB
#Note that the F based TRP is specified already in the forecast file 
#the output is already saved as the code runs in the respective folders
#main output to then compute performance metrics is the outlist.text file created for each iteration
foreach(itr = 1:100, .packages = c('r4ss','dplyr','reshape2','tidyverse')) %dopar% { PBF_MSE_hs1_for_sam24_ncmm(hsnum,hcrnum,scnnum,itr, Bthr = 0.20, Blim = 0.077,sa=1,Fmin=0.43,lag=1,obse=3,aspm="aspmr-f1f3",yfor=c(2015:2022),tacl=25,is_qcreep=is_qcreep,is_hi_discard=is_hi_discard,is_recindex=is_recindex, is_totbio=is_totbio, is_newerr=is_newerr, nerr=nerr, is_yrtm=is_yrtm,is_excir=is_excir, is_100=is_100)}

#terminate cluster
stopCluster(cl)

##################---------------------------------------------------------RUN ANOTHER OM SCENARIO---------------------------------------------------------####################################
#Set the scenario
scnnum = 9

is_qcreep = FALSE # Reference set
is_hi_discard = FALSE # Reference set
is_recindex = FALSE # Reference set
is_totbio = FALSE # Reference set
is_newerr = FALSE #no change in error of recruitment index
is_yrtm = FALSE #use year before terminal
nerr = 0.2 #recruitment index error of base
is_excir = FALSE #no exceptional circumstances
is_100 = FALSE

#NOTE: Must specify scnnum for q creep conditioning
if(scnnum==101){
  is_qcreep = TRUE
}
#NOTE: Must specify scnnum for run with rec index
if(scnnum==100|scnnum==200|scnnum==500){
  is_recindex = TRUE
}

if(scnnum==300|scnnum==500){
  is_totbio = TRUE
}

if(scnnum==400){
  is_newerr = TRUE
  nerr = 0.05
}

#Set the harvest strategy (i.e. the hcr shape)
hsnum = 2

if(hsnum==5|hsnum==6){
  is_hi_discard = TRUE
}

#Initiate cluster
cl= makeCluster(no_cores)
registerDoParallel(cl)

#Run the MSE code for specified number of iterations
#Bthr is the SSB based biomass reference point. It represents the fraction of unfished SSB
#Blim is the limit reference point representing the fraction of unfished SSB
#Note that the F based TRP is specified already in the forecast file 
#the output is already saved as the code runs in the respective folders
#main output to then compute performance metrics is the outlist.text file created for each iteration
foreach(itr = 1:100, .packages = c('r4ss','dplyr','reshape2','tidyverse')) %dopar% { PBF_MSE_hs1_for_sam24_ncmm(hsnum,hcrnum,scnnum,itr, Bthr = 0.20, Blim = 0.077,sa=1,Fmin=0.43,lag=1,obse=3,aspm="aspmr-f1f3",yfor=c(2015:2022),tacl=25,is_qcreep=is_qcreep,is_hi_discard=is_hi_discard,is_recindex=is_recindex, is_totbio=is_totbio, is_newerr=is_newerr, nerr=nerr, is_yrtm=is_yrtm,is_excir=is_excir, is_100=is_100)}

#terminate cluster
stopCluster(cl)

##################RUN ANOTHER SCENARIO####################################
#Set the scenario
scnnum = 10

is_qcreep = FALSE # Reference set
is_hi_discard = FALSE # Reference set
is_recindex = FALSE # Reference set
is_totbio = FALSE # Reference set
is_newerr = FALSE #no change in error of recruitment index
is_yrtm = FALSE #use year before terminal
nerr = 0.2 #recruitment index error of base
is_excir = FALSE #no exceptional circumstances
is_100 = FALSE

#NOTE: Must specify scnnum for q creep conditioning
if(scnnum==101){
  is_qcreep = TRUE
}
#NOTE: Must specify scnnum for run with rec index
if(scnnum==100|scnnum==200|scnnum==500){
  is_recindex = TRUE
}

if(scnnum==300|scnnum==500){
  is_totbio = TRUE
}

if(scnnum==400){
  is_newerr = TRUE
  nerr = 0.05
}

#Set the harvest strategy (i.e. the hcr shape)
hsnum = 2

if(hsnum==5|hsnum==6){
  is_hi_discard = TRUE
}

#Initiate cluster
cl= makeCluster(no_cores)
registerDoParallel(cl)

#Run the MSE code for specified number of iterations
#Bthr is the SSB based biomass reference point. It represents the fraction of unfished SSB
#Blim is the limit reference point representing the fraction of unfished SSB
#Note that the F based TRP is specified already in the forecast file 
#the output is already saved as the code runs in the respective folders
#main output to then compute performance metrics is the outlist.text file created for each iteration
foreach(itr = 1:100, .packages = c('r4ss','dplyr','reshape2','tidyverse')) %dopar% { PBF_MSE_hs1_for_sam24_ncmm(hsnum,hcrnum,scnnum,itr, Bthr = 0.20, Blim = 0.077,sa=1,Fmin=0.43,lag=1,obse=3,aspm="aspmr-f1f3",yfor=c(2015:2022),tacl=25,is_qcreep=is_qcreep,is_hi_discard=is_hi_discard,is_recindex=is_recindex, is_totbio=is_totbio, is_newerr=is_newerr, nerr=nerr, is_yrtm=is_yrtm,is_excir=is_excir, is_100=is_100)}

#terminate cluster
stopCluster(cl)

Sys.time()

