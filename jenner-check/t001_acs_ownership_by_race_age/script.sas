/* Adapted from "FL HJR1369 2024 Policy Analysis.sas", Section III: Demographic Statistics.
   Source used a libname-resident ACS/IPUMS extract (acs.agerace); this bundle substitutes
   a small mock IPUMS-shaped sample (statefip, age, ownershp, hispan, race, perwt) inlined
   with DATALINES, and drops the final ODS EXCEL export (no writable output path in this
   environment). The filtering, PROC FREQ, and the macro-variable/own-vs-rent ratio block are
   otherwise unchanged from the original. */

data agerace;
	input statefip age ownershp hispan race perwt;
	datalines;
12 22 1 0 1 105
12 45 1 0 1 98
12 67 1 0 1 120
12 29 2 0 1 87
12 71 1 0 1 140
12 19 1 0 2 60
12 33 2 0 2 75
12 54 1 0 2 110
12 80 1 0 2 130
12 25 1 1 9 90
12 41 2 1 9 85
12 66 1 1 9 115
12 20 1 0 4 55
12 36 1 0 4 70
12 72 1 0 4 125
12 28 2 0 4 60
12 999 1 0 1 50
12 16 1 0 1 40
12 30 1 0 1 999
99 30 1 0 1 100
;
run;

proc contents data=agerace varnum noprint;
run;

proc sql noprint;
	select count(*) as own from agerace where ownershp=0;
	select count(*) as age from agerace where age=999;
quit;

/*Filter & Check*/
data agerace;
set agerace;
if statefip=12 and age gt 17 and age ne 999 and ownershp ne 0 and hispan ne 9;
run;

proc freq data=agerace noprint;
tables age;
run;

proc sql noprint;
select count(*) format=comma12. as own from agerace where ownershp=1;
select count(*) format=comma12. as rent from agerace where ownershp=2;
quit;

proc sql outobs=5 noprint;
select * from agerace where age lt 41 and race=1 and hispan=0 and ownershp=1;
quit;

/*Macvar sandbox*/

proc sql noprint;
select sum(perwt) into :ywo from agerace where age lt 30 and race=1 and hispan=0 and ownershp=1;
select sum(perwt) into :wo from agerace where race=1 and hispan=0 and ownershp=1;
select sum(perwt) into :yw from agerace where age lt 30 and race=1 and hispan=0;
select sum(perwt) into :ybo from agerace where age lt 30 and race=2 and hispan=0 and ownershp=1;
select sum(perwt) into :yb from agerace where age lt 30 and race=2 and hispan=0;
select sum(perwt) into :bo from agerace where race=2 and hispan=0 and ownershp=1;
select sum(perwt) into :ylo from agerace where age lt 30 and hispan=1 and ownershp=1;
select sum(perwt) into :yl from agerace where age lt 30 and hispan=1;
select sum(perwt) into :lo from agerace where hispan=1 and ownershp=1;
select sum(perwt) into :yao from agerace where age lt 30 and race between 4 and 6 and hispan=0 and ownershp=1;
select sum(perwt) into :ya from agerace where age lt 30 and race between 4 and 6 and hispan=0;
select sum(perwt) into :ao from agerace where race between 4 and 6 and hispan=0 and ownershp=1;
select sum(perwt) into :owo from agerace where age gt 29 and race=1 and hispan=0 and ownershp=1;
select sum(perwt) into :ow from agerace where age gt 29 and race=1 and hispan=0;
select sum(perwt) into :obo from agerace where age gt 29 and race=2 and hispan=0 and ownershp=1;
select sum(perwt) into :ob from agerace where age gt 29 and race=2 and hispan=0;
select sum(perwt) into :olo from agerace where age gt 29 and hispan=1 and ownershp=1;
select sum(perwt) into :ol from agerace where age gt 29 and hispan=1;
select sum(perwt) into :oao from agerace where age gt 29 and race between 4 and 6 and hispan=0 and ownershp=1;
select sum(perwt) into :oa from agerace where age gt 29 and race between 4 and 6 and hispan=0;
quit;

/*Own vs rent by age 30 by race*/

data stats;
ywo=&ywo./&wo;
ybo=&ybo./&bo;
ylo=&ylo./&lo;
yao=&yao./&ao;
owo=&owo./&wo;
obo=&obo./&bo;
olo=&olo./&lo;
oao=&oao./&ao;
run;

/*More SumStats*/
proc sql;
select sum(perwt) as young format=comma16. from agerace where age<30;
select sum(perwt) as old format=comma16. from agerace where age>29;
select sum(perwt) as boomer format=comma16. from agerace where age>64;
select sum(perwt) as nonboomer format=comma16. from agerace where age<65;
quit;

proc print data=stats noobs;
run;
