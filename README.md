#####Title:#####
Forest Biomass-Demography Vizualization App

#####Background:#####
In a given forest stand, the realtive number of trees in a given size class, ranging from the smallest saplings to the largest and most mature trunks, is broadly referred to as the forest "structure". A lot of forestry and siviculture research has sought to understand nuances of a forests' structure. For example, how does a forests' structure change over time? Recover after disturbance? Influence productivity (both commercial and ecological)? 

Forest structure can be thought of as the product of two basic inputs: mortality (trees leaving the forest) and recruitemnt (new trees sprouting and entering the forest). Briefly, in 1898, François Henri de Lallemant de Liocourt noticed that representing tree density (stems per hectare) in a semi-log relationship yeilded a fairly linear line (log(stems/ha) by stem diameter). Further work highlighted that such a line could be fitted with a linear regression, and that the slope of that line could be transformed into what eventually became known colloquially as the Baseline Relative Mortality (BRM). In short, the BRM of a stand is the percent of stems in each size class that must die as they grow into the next size class. Another forest term to descibe this phenomeon is "thinning". Therefore, BRM is thought of a simple way to model the general mortality level in a forest across all size classes. 

In addition to BRM, researchers have used the antilog of the y-intercept of the same linear model to define the amount of expected recruitement. This value is dubbed the Estimated Sapling Abundance, or ESA. 

Combined, the BRM and ESA of a stand are convienent ways to condense the structure of a forest into two straight-forward values.

#####Problem:#####
While the concepts of BRM and ESA are realtively straight forward, understanding how changes in one or the other influcence the structure of a forest, is less comphrehensible. Further, I sought to understand how the change in BRM, ESA, or both effect the aboveground biomass of a stand. For example, could a stand of small stems of sufficient density (i.e., very ESA and BRM) ever match the total biomass of a mature stand (i.e., low ESA and BRM)? 

#####Solution:#####
I built this R Shiny app that allows one to toggle BRM and ESA to visualize the outcome of total biomass as well as the distribution of biomass across sizeclasses. 

#####Outcome:#####
This data visualization tool helps the user understand the relationship between the drivers of forest structure and the productivity output. This tool facilitates in silico hypothesis development and advances the data analytic cycles. 