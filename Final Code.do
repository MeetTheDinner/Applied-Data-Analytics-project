cd "C:\Users\christopher.newell24\OneDrive - John Cabot University\ECMKT 361\Project\Data"
import delimited "C:\Users\christopher.newell24\OneDrive - John Cabot University\ECMKT 361\Project\Data\rents_clean.csv", clear
*use "rents_clean_complete.dta", clear
cd "C:\Users\christopher.newell24\OneDrive - John Cabot University\ECMKT 361\Project\Results" 

***Data Preparations***

*Renames and replaces region labels for consistency
replace regione = "sicilia" if regione == "palermo"
replace regione = "lombardia" if regione == "milano"
replace regione = "marche" if regione == "ancona"
replace regione = "puglia" if regione == "bari"
replace regione = "calabria" if regione == "catanzaro"
replace regione = "friuli-venezia-giulia" if regione == "trieste"
replace regione = "abruzzo" if regione == "l-aquila"
replace regione = "campania" if regione == "napoli"
replace regione = "piemonte" if regione == "torino"
replace regione = "veneto" if regione == "venezia"
replace regione = "liguria" if regione == "genova"
gen regione_2 =lower(trim(regione)) //creates new variable that eliminates upper-cases
drop if length(regione_2) < 2 //elimiates missing variables
drop regione
rename regione_2 regione

gen citta_2 =lower(trim(citta))
drop if length(citta_2) < 2
drop citta
rename citta_2 citta

gen q_2 =lower(trim(quartiere))
drop if length(q_2) < 2
drop quartiere
rename q_2 quartiere

gen date_num = date(datetime, "DMY")
format date_num %tdDD/NN/CCYY
gen year = year(date_num)

encode bagniperstanza , gen("bagni_x_stanza")
encode ultimopiano , gen("ultimo_piano")
encode stanze , gen("stanza")
encode stato, gen("stato_cond")
encode classeenergetica , gen("c_energia")

drop bagniperstanza ultimopiano datetime stanze stato classeenergetica

label var regione "Region"
label var citta "City"
label var quartiere "District"
label var prezzo "Rent in €"
label var postiauto "Garage"
label var bagni "Number of bathrooms"
label var stato_cond "Condition"
label var stanza "Rooms"
label var c_energia "Energy class"
label var riscaldamentocentralizzato "Central heating"
label var vistamare "Sea view"
label var superficie "Surface area m^2"
label var balcone "Balcony"
label var arredato "Furnished"
label var cantina "Basement/Cellar"
label var giardinocomune "Public garden"
label var giardinoprivato "Private garden"
label var appartamento "Apartment"
label var villa "Villa"
label var attico "Attic"
label var fibraottica "Fiber optic cables"
label var ultimo_piano "Top floor"
label var cancelloelettrico "Electric gate"
label var piscina "Swimming pool"
label var loft "Loft"
label var portiere "Guard"
label var impiantoallarme "Home security system"
label var mansarda "Bedroom attic"
label var esposizioneesterna "Exposed lighting"
label var impiantotv "Wall TV"
label var year "Year"
label var date_num "Date of Publication"

misstable summarize //check for any missing variables
drop if prezzo ==. //Drops all listings without a price
drop if superficie ==. 
drop if year != 2023 
drop year 
drop if stanza ==.
drop if bagni ==.
drop if c_energia ==.
drop if stato_cond ==.
drop if vistamare  ==.
drop if riscaldamentocentralizzato ==. //No missing values reported in numberic variables

gen price_meter = prezzo / superficie
label var price_meter "Price per square meter"

rename c_energia energy
rename citta city
rename quartiere district 
rename regione region
rename prezzo price
rename postiauto garage
rename bagni bath
rename impiantotv tv_wall
rename vistamare view_sea
rename superficie surface_area
rename riscaldamentocentralizzato heating
rename fibraottica fiber_optic
rename cancelloelettrico gate_electric
rename cantina basement
rename impiantoallarme security_sys
rename giardinocomune garden_public
rename giardinoprivato garden_private
rename piscina pool
rename interaproprieta owner_present
rename appartamento apartment
rename balcone balcony
rename arredato furnished
rename date_num date
rename ultimo_piano top_floor
rename stato_cond condition
rename bagni_x_stanza bath_ratio
rename attico attic
rename portiere guard
rename esposizioneesterna exposure
rename stanza rooms
rename mansarda mansard_roof

label var bath_ratio "Bathrooms per room"
label var owner_present "Owner lives in building"
label define l_condizione 1 "Good/Liveable" 2 "Remodeling" 3 "New/Under Construction" 4 "Great/Remodeled"
label values condition l_condizione
label define l_dummy 0 "No" 1 "Yes"
label values garage view_sea heating furnished balcony tv_wall exposure fiber_optic gate_electric basement garden_public garden_private security_sys guard pool villa owner_present apartment attic loft mansarda top_floor l_dummy

* These are considerations for dropping values >p99 & <p1 for price, surface area, price per meter squared
tabstat price, stat(count mean sd min max p1 p5 p10 p25 med p50 p75 p90 p95 p99 iqr)
drop if price < 275 //Eliminates prices < p1 values
drop if price > 6000 //Eliminates prices > p99 values

tabstat surface_area, stat(count mean sd min max p1 p5 p10 p25 med p50 p75 p90 p95 p99 iqr)
drop if surface_area < 21 //Eliminates prices < p1 values
drop if surface_area > 190 //Eliminates prices > p99 values

tabstat price_meter, stat(count mean sd min max p1 p5 p10 p25 med p50 p75 p90 p95 p99 iqr)
drop if price_meter < 3.89
drop if price_meter > 72.5

bysort city: gen city_count = _N
label var city_count "City frequency"
gen large_city = (city_count >= 1000)
label var large_city "Cities with at least 1000 listings"
gen small_city = (city_count >= 100 & city_count <1000)
label var small_city "Cities with at least 100 listings"
label values large_city small_city l_dummy

gen section =. //Creating new variable for regions based on general location in Italy.
label define l_section 0 "Islands" 1 "South" 2 "Center" 3 "North"
recode section (missing = 0) if region == "sicilia"
recode section (missing = 0) if region == "sardegna"
recode section (missing = 1) if region == "calabria"
recode section (missing = 1) if region == "basilicata"
recode section (missing = 1) if region == "puglia"
recode section (missing = 1) if region == "campania"
recode section (missing = 1) if region == "molise"
recode section (missing = 1) if region == "abruzzo"
recode section (missing = 2) if region == "lazio"
recode section (missing = 2) if region == "umbria"
recode section (missing = 2) if region == "marche"
recode section (missing = 2) if region == "toscana"
recode section (missing = 3)
label var section "North, Center, South or Islands"
label values section l_section
sort region city district

recode top_floor (2=1) (1=0)//error noted about top floor variable
replace city = "forlì" if city == "forlà¬"
replace region = "trentino-alto adige" if region == "trentino-alto-adige"
replace region = "friuli-venezia giulia" if region == "friuli-venezia-giulia"
replace city = proper(city)
replace region = proper(region)

*Variables dropped as no observations listed these features
drop owner_present guard security_sys tv_wall
drop if bath_ratio > 1 //Who needs more than one bathroom per room?
drop if apartment != 1 //Only examine apartments
drop if bath >3 // 54 obs had bathroom counts between 4 to 7. Max room count was 5.
drop apartment mansard_roof attic loft

order region section city city_count small_city large_city district date price surface_area price_meter rooms bath bath_ratio condition energy top_floor furnished villa heating view_sea balcony garage garden_public garden_private exposure fiber_optic basement pool gate_electric

cd "C:\Users\christopher.newell24\OneDrive - John Cabot University\ECMKT 361\Project\Data"
save rents_v2.dta, replace

***Exploratory Data Analysis***
cd "C:\Users\christopher.newell24\OneDrive - John Cabot University\ECMKT 361\Project\Results"

summarize
summarize city_count
summarize small_city 
summarize large_city
tabstat price_meter, by (section) stats (mean, max, min, range, sd, p50)
tabstat price_meter, by (small_city) stats (mean, max, min, range, sd, p50)
tabstat price_meter, by (large_city) stats (mean, max, min, range, sd, p50)
tabstat price_meter, by (rooms) stats (mean, max, min, range, sd, p50)
tabstat price_meter, by (surface_area) stats (mean, max, min, range, sd, p50)
graph bar (mean) price_meter, over (section)
graph bar (mean) price_meter, over (small_city)
graph bar (mean) price_meter, over (large_city)
correlate price_meter section large_city small_city

tab region, nofreq
tab section
tab small_city
tab city if city_count > 999

***Cluster Analysis***
summarize

summarize city_count
 
summarize small_city 

summarize large_city

tabstat price_meter, by (section) stats (mean, max, min, range, sd, p50)

tabstat price_meter, by (small_city) stats (mean, max, min, range, sd, p50)

tabstat price_meter, by (large_city) stats (mean, max, min, range, sd, p50)

graph bar (mean) price_meter, over(section) ///
    title("Mean Price per m² by Section")

graph bar (mean) price_meter, over(small_city) ///
    title("Mean Price per m² by Small City")

graph bar (mean) price_meter, over(large_city) ///
    title("Mean Price per m² by Large City")

correlate price_meter section large_city small_city

* Cluster analysis

cluster kmedians section city_count small_city large_city surface_area price_meter rooms bath_ratio, k(6) start(krandom) name (clus1)

label var clus1 "Rental market clusters (k=6)"

tab clus1

foreach num of numlist 1/6 {
    display "Cluster number `num'"
    summarize section city_count small_city large_city surface_area price_meter rooms bath_ratio ///
        if clus1 == `num'
}

graph bar (mean) surface_area, over(clus1) ///
    title("Mean Surface Area by Cluster")

graph bar (mean) price_meter, over(clus1) ///
    title("Mean Price per m² by Cluster")

graph bar (mean) small_city, over(clus1) ///
    title("Mean Small_city  by Cluster")

graph bar (mean) large_city, over(clus1) ///
    title("Mean Large_city by Cluster")
	
graph bar (mean) section, over(clus1) ///
    title("Mean Section by Cluster")

graph bar (mean) city_count, over(clus1) ///
    title("Mean City Count by Cluster")

graph bar (mean) rooms, over(clus1) ///
    title("Mean Rooms by Cluster")

graph bar (mean) bath_ratio, over(clus1) ///
    title("Mean Bath Ratio by Cluster")

graph box price_meter, over(clus1) ///
    title("Distribution of Price per m² by Cluster") ///

***Linear Regression***

*Simple regression model:
regress price surface_area
twoway scatter price surface_area || lfit price surface_area

*Multiple regression models:
regress price surface_area price_meter

*Evaluating based on apartment features
regress price i.section large_city surface_area price_meter rooms bath condition energy top_floor furnished heating view_sea garage exposure fiber_optic basement pool gate_electric

***GeoMapping***

*Creating a collapsed dataset of medians of importand variables
collapse (median) section price surface_area price_meter rooms bath, by(region)
save "C:\Users\christopher.newell24\OneDrive - John Cabot University\ECMKT 361\Project\Data\regions_of_italy\rents_collapsed_medians.dta"

cd "C:\Users\christopher.newell24\OneDrive - John Cabot University\ECMKT 361\Project\Data\regions_of_italy"
use "rents_collapsed_medians.dta", clear
gen int stid = .
order stid

*These are to match the dataset provided
recode stid (missing = 1) if region == "Piemonte"
recode stid (missing = 2) if region == "Valle-D-Aosta"
recode stid (missing = 3) if region == "Lombardia"
recode stid (missing = 4) if region == "Trentino-Alto Adige"
recode stid (missing = 5) if region == "Veneto"
recode stid (missing = 6) if region == "Friuli-Venezia Giulia"
recode stid (missing = 7) if region == "Liguria"
recode stid (missing = 8) if region == "Emilia-Romagna"
recode stid (missing = 9) if region == "Toscana"
recode stid (missing = 10) if region == "Umbria"
recode stid (missing = 11) if region == "Marche"
recode stid (missing = 12) if region == "Lazio"
recode stid (missing = 13) if region == "Abruzzo"
recode stid (missing = 14) if region == "Molise"
recode stid (missing = 15) if region == "Campania"
recode stid (missing = 16) if region == "Puglia"
recode stid (missing = 17) if region == "Basilicata"
recode stid (missing = 18) if region == "Calabria"
recode stid (missing = 19) if region == "Sicilia"
recode stid (missing = 20) if region == "Sardegna"
save "rents_collapsed_medians.dta", replace

*Installation of plugins verification
ssc install shp2dta
ssc install spmap

shp2dta using reg2011, data("regattr.dta") coord("regcoord.dta") genid(stid) gencentroids(cc) replace

use "regattr.dta", clear
spmap using "regcoord.dta", id(stid) ocolor(black) osize(vthin)

use "regattr.dta", clear
merge 1:1 stid using "rents_collapsed_medians.dta"
save "rents_collapsed_medians.dta", replace

spmap price using "regcoord.dta", id(stid) fcolor(Reds) ocolor(black) osize(thin ..) legend(position(2)) legtitle("Median Apartment Rents (€)")

spmap surface_area using "regcoord.dta", id(stid) fcolor(Blues) ocolor(black) osize(thin ..) legend(position(2)) legtitle("Median Surface Area of Aparments (m^2)")

spmap price_meter using "regcoord.dta", id(stid) fcolor(Greens) clmethod(custom) clbreaks(5 7.5 10 12.5 15 17.5 21) ocolor(black) osize(thin ..) legend(position(2)) legtitle("Median Price per Meter Squared (€)")