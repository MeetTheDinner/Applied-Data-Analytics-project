cd "C:\Users\christopher.newell24\OneDrive - John Cabot University\ECMKT 361\Project\Data"
import delimited "C:\Users\christopher.newell24\OneDrive - John Cabot University\ECMKT 361\Project\Data\rents_clean.csv", clear
*use "rents_clean_complete.dta", clear
cd "C:\Users\christopher.newell24\OneDrive - John Cabot University\ECMKT 361\Project\Results" 
*log rent_set.log, replace text 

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

*Managing the date of publication variables
gen date_num = date(datetime, "DMY")
format date_num %tdDD/NN/CCYY //formats newly generated variable
gen year = year(date_num) //generates only years
*96.16%, or 119,529 obs within the year 2023.

*Encoding numberic values
encode bagniperstanza , gen("bagni_x_stanza")
encode ultimopiano , gen("ultimo_piano")
encode stanze , gen("stanza")
encode stato, gen("stato_cond")
encode classeenergetica , gen("c_energia")

*encode regione, gen (regione_enc)
*drop if regione_enc ==1 //Missing attributes were assigned 1 in encoding

drop bagniperstanza ultimopiano datetime stanze stato classeenergetica //Drops string-only variables

*Reorders variables
order regione citta quartiere prezzo superficie date_num year postiauto bagni bagni_x_stanza ultimo_piano stanza stato_cond c_energia vistamare riscaldamentocentralizzato arredato balcone impiantotv esposizioneesterna fibraottica cancelloelettrico cantina giardinocomune giardinoprivato impiantoallarme portiere piscina villa interaproprieta appartamento attico loft mansarda

*Adding labels to variable names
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

label define l_condizione 1 "Good/Liveable" 2 "Remodeling" 3 "New/Under Construction" 4 "Great/Remodeled"


*This portion is now dedicated to dropping obaservations with inacurate or inadequite variables that cannot be used in any future models.

misstable summarize //check for any missing variables
drop if prezzo ==. //Drops all listings without a price
*drop if prezzo <100 // Dropping missing prices, scams, & obvious outliers
*drop if superficie <10 //Drops all apartments that are too small physically
*World record for smallest apartment is 2m while 61 observations list a 1m surface, obviously impossible
drop if superficie ==. //Drops listings without info on surface area
drop if year != 2023 //Keep in year 2023 as this is not a panel or time series dataset
drop year //Variable no longer needed as all in year 2023
drop if stanza ==.
drop if bagni ==.
drop if c_energia ==.
drop if stato_cond ==.
drop if vistamare  ==.
drop if riscaldamentocentralizzato ==. //No missing values reported in numberic variables

* These are considerations for dropping values >p99 & <p1 for price & surface area
tabstat prezzo, stat(count mean sd min max p1 p5 p10 p25 med p50 p75 p90 p95 p99 iqr)
drop if prezzo < 275 //Eliminates prices < p1 values
drop if prezzo > 6000 //Eliminates prices > p99 values

tabstat superficie , stat(count mean sd min max p1 p5 p10 p25 med p50 p75 p90 p95 p99 iqr)
drop if superficie < 21 //Eliminates prices < p1 values
drop if superficie > 190 //Eliminates prices > p99 values
*/

save rents.dta, replace

*log close