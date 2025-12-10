cd "C:\Users\christopher.newell24\OneDrive - John Cabot University\ECMKT 361\Project\Data"
use "rents_V2.dta"
cd "C:\Users\christopher.newell24\OneDrive - John Cabot University\ECMKT 361\Project\Results"

***Tabulations***
tab region, nofreq
tab section
tab small_city
tab city if city_count > 999


***Linear Regression***

*Simple regression model:
regress price surface_area
twoway scatter price surface_area || lfit price surface_area //create lfit scatter for regression

*Multiple regression models:

regress price surface_area price_meter

*Evaluating based on apartment features
regress price surface_area price_meter rooms bath bath_ratio condition energy top_floor furnished heating view_sea balcony garage exposure fiber_optic basement pool gate_electric

*Evaluating based on if a place is rural, a small city or a large city
regress price surface_area price_meter i.section if small_city == 0 & large_city == 0
regress price surface_area price_meter i.section if small_city == 1
regress price surface_area price_meter i.section if large_city == 1

***GeoMapping***