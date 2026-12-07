#Combine outputs from all iterations in one dataframe

library(r4ss)

#specify assessment frequency
tasmt = 2

#we are projecting 24 years into the future
#we assume the assessment occurs every 3 years, so there are 10 assessment time steps 
#below we specify when those happen in the 24 years time series as first management action really occurs three years into the simulation
asmt_t = seq(2, 23, by=tasmt)

#specify the harvest strategy that is being run
hsnum = 1
hs = paste(hsnum, "/", sep = "")

#specify the HCRs that were run
hcrnumv = c(17)
#for(hcrnumv in 9:10) { 
#Specify the scenario being run
#snum = 21
for(snum in c(6)) { 
#for(snum in 9:10) { 
scn = paste(snum, "/", sep ="")

#Specify parent directories path 
pdir= "I:/PBF_MSE/"
#pdir = "C:/Users/desiree.tommasi/Documents/Bluefin/PBF_MSE/"
#pdir = "C:/Users/FRDScientist/Documents/Desiree/MSE_2/MSE_ALB/"

for (j in 1:length(hcrnumv)){
  
  #specify the hcr to extract
  hcrnum = hcrnumv[j]
  hcr = paste(hcrnum, "/", sep = "")
  
  #Extract results from each iteration and add to the same matrix
  itrn =NA
  
  for (itr in 1:100){
    #check what is in the working directory
    itr_d= paste(pdir, hs, hcr, scn, itr, sep = "")
    
    itr_f = list.files(itr_d)
    
    #only extract data if EM completed
    
    if ("outlist.txt" %in% itr_f == TRUE){
      itrn = c(itrn,itr)
    }
  }
  
  itrn = itrn[-1]
  ind = seq(1,(length(itrn)*(length(asmt_t)*tasmt)-(tasmt-2)), by = (length(asmt_t)*tasmt)-(tasmt-2))
  smat = matrix(NaN, nrow = (length(itrn)*(length(asmt_t)*tasmt)-(tasmt-2)), ncol = 49)
  smat = as.data.frame(smat)
  
  
  for (itr in 1:length(itrn)) {
    for (c in 1:48){
      #import simulation data fo reach iteration
      dat= read.table(paste(pdir,hs, hcr, scn, itrn[itr],"/outlist.txt", sep =""))
      smat[ind[itr]:(ind[itr]+((length(asmt_t)*tasmt)-(tasmt-2)-1)), ] = dat
    }
    #add a column to specify the iteration
    smat[ind[itr]:(ind[itr]+((length(asmt_t)*tasmt)-(tasmt-2)-1)), 49] = rep(itrn[itr], (length(asmt_t)*tasmt)-(tasmt-2))
  }
  
  names(smat) = c(names(dat),"itr")
  
  #save output to file
  write.table(smat, paste(pdir,hs,hcr, scn, "/outmat",hsnum,hcrnum,snum,".txt", sep =""))
  
}
}