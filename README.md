# Pacific Bluefin Tuna Management Strategy Evaluation

This repository contains the code to run a management strategy
evaluation (MSE) for Pacific Bluefin tuna for the candidate harvest control rules 
proposed by the IATTC and WCPFC NC Joint Working Group.
The repository is intended to be a code sharing and collaboration platform for all the
members of the ISC Pacific Bluefin Working Group (PBFWG) that are
working on developing and testing the MSE.

Note that both the operating and estimation models are based on the
Stock Synthesis software. The operating model is based on the ISC PBFWG
2024 assessment model. Note that the code was written
for a Windows operating system and tested with SS version V3.30.22.1, R
version 4.3.1, and r4ss package 1.49.2.

## Getting started with running the PBF MSE

-   Clone the repository your computer. It contains all the directories
    and files needed to run the MSE for each scenario (OM), harvest strategy,
    and harvest control rule. There are 21 OMs, but OM 8 was not used has it had convergence issues.
    There a robustness test OM, 101, which is for the effort creep robustness test.
    Each OM folder has the .par, .dat, and .ctl files as well as the EM folder with the EM .ctl file.
    The harvest strategy defines what EPO:WCPO relative impact to use by directing the path to the right forecast file.
    There are 6 harvest strategy folders.
    Folder 1 is for the reference set with EPO:WCPO impact of 20:80.
    Folder 2 is for the reference set with EPO:WCPO impact of 30:70.
    Folder 3 is for the recruitment drop robustness set with EPO:WCPO impact of 20:80.
    Folder 4 is for the recruitment drop robustness set with EPO:WCPO impact of 30:70.
    Folder 5 is for the doubling of discards robustness set with EPO:WCPO impact of 20:80.
    Folder 6 is for the doubling of discards robustness set with EPO:WCPO impact of 30:70.
    Each harvest strategy folder contains a directory for each HCR tested. The HCR numbers reflect those from the first MSE runs.
    HCR folders have not been relabeled to reflect the final HCRs labels used in the final MSE report.
    See below for a translation of the numbers to the HCRs contained in the final report.
    HCR 1, 2, and 17 are the same, but if under harvest strategies with impact 30:70 they are 9, 10, 18
    HCR 5 is HCR 3 and HCR 11 under harvest strategies with impact 30:70 
    HCR 6 is HCR 4 and HCR 12 under harvest strategies with impact 30:70
    HCR 8 is HCR 5 and HCR 13 under harvest strategies with impact 30:70
    HCR 9 is HCR 6 and HCR 14 under harvest strategies with impact 30:70
    HCR 10 is HCR 7 and HCR 15under harvest strategies with impact 30:70
    HCR 12 is HCR 8 and HCR 16 under harvest strategies with impact 30:70 
    Note that you need to keep the directory structure as is.
    The numbered directory has the following format
    *harvest strategy/hcr/scenario/iteration/time step*
-   Change paths at the start of *PBF_MSE_prll_all_hcrs_sam24_ncmm.R* or *PBF_MSE_prll_newport.R*to
    reflect the path where the PBF_MSE folder is on your computer.
-   This code calls the *PBF_MSE_hs1_for_sam24_ncmm.R* wrapper function that runs the MSE.  you need to change the path at the start of this function as well to reflect the path where the PBF_MSE folder is on your computer. 
-   Run the code first for one hcr and iteration to make sure the it works. You can also 
    run the simulation with no EM by selecting sa=0 instead of 1 in the call to the *PBF_MSE_hs1_for_sam24_ncmm.R* function.
-   Go over the *PBF_MSE_hs1_for_sam24_ncmm.R code* to make sure you understand what it
    does. Open it and run bits of it (for example, only run tstep=1 in
    the loop, making sure you have all the inputs specified in
    *PBF_MSE_hs1_for_sam24_ncmm.R*). All the functions it calls are in the
    PBF_MSE/Rcode directory so you can look them up to see if they need
    any modifications or check for bugs.
-   When you finish running, you should see in RStudio the output of the
    outmat table that collects all the information to generate
    performance metrics. This information is also saved as a text file,
    *outlist.txt*.
