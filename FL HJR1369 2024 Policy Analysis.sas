/****************************************************
Contents

I. FDOR Databse Import
II. Primary Analytical Framework
III. Demographic Statistics
IV. Appendices

****************************************************/


/******************************
I. FDOR Database Import
*******************************/
options nocenter msglevel=i;
/*filename loglst "<path>\CountyLoss.loglst";*/
/*proc printto log=loglst print=loglst new;*/

/*Set directory*/
libname tax "<path>";

/*Pipe in county tax rolls*/

filename csvs pipe 'dir /b "<path>"';
data file_list;
	infile csvs truncover;
		input filename $100.;
run;
data file_list;
	set file_list;
		filename=strip(filename);
run;

/*List*/
proc sql;
	select filename into :file_list separated by ' ' from file_list;
quit;
%put &file_list;

/*Automate format import*/

%macro massimport;
	%do file_n=1 %to %sysfunc(countw(&file_list,' '));
		%let file=%scan(&file_list,&file_n,' ');
		data _%eval(&file_n+10);
			infile "<path>\&file" dlm=',' 
				dsd firstobs=2 missover lrecl=32767;
			input
				co_no :2.
				parcel_id :$26.
				file_t :$1.
				asmnt_year :4.
				bas_strt :2.
				atv_strt :1.
				grp_no :1.
				dor_uc :3.
				spass_cd :1.
				jv :12.
				jv_chng :12.
				jv_chng_cd :2.
				av_sd :12.
				av_nsd :12.
				tv_sd :12.
				tv_nsd :12.
				jv_hmstd :12.
				av_hmstd :12.
				jv_non_hmstd_resd :12.
				av_non_hmstd_resd :12.
				jv_resd_non_resd :12.
				av_resd_non_resd :12.
				jv_class_use :12.
				av_class_use :12.
				jv_h2o_rechrge :12.
				jv_h2o_rechrge :12.
				av_h2o_rechrge :12.
				jv_consrv_lnd :12.
				av_consrv_lnd :12.
				jv_hist_com_prop :12.
				av_hist_com_prop :12.
				jv_hist_signf :12.
				av_hist_signf :12.
				jv_wrkng_wtrfnt :12.
				av_wrkng_wtrfnt :12.
				nconst_val :12.
				del_val :12.
				par_splt :5.
				distr_cd :1.
				distr_yr :4.
				lnd_val :12.
				lnd_units_cd :1.
				no_lnd_unts :12.
				lnd_sqfoot :12.
				dt_last_inspt :4.
				imp_qual :1.
				const_class :1.
				eff_yr_blt :4.
				act_yr_blt :4.
				tot_lvg_area :12.
				no_buldng :4.
				no_res_unts :4.
				spec_feat_val :12.
				multi_par_sal1 :$1.
				qual_cd1 :1.
				vi_cd1 :$1.
				sale_prc1 :12.
				sale_yr1 :4.
				sale_mo1 :2.
				or_book1 :$6.
				or_page1 :$6.
				clerk_no1 :20.
				sal_chng_cd1 :1.
				multi_par_sal2 :$1.
				qual_cd2 :2.
				vi_cd2 :$1.
				sale_prc2 :12.
				sale_yr2 :4.
				sale_mo2 :2.
				or_book2 :$6.
				r_page2 :$6.
				clerk_no2 :20.
				sal_chng_cd2 :1.
				own_name :$50.
				own_addr1 :$40.
				own_addr2 :$40.
				own_city :$40.
				own_state :$25.
				own_zipcd :$5.
				own_state_dom :$2.
				fidu_name $
				fidu_addr1 $
				fidu_addr2 $
				fidu_city $
				fidu_state $
				fidu_zipcd $
				fidu_cd $
				s_legal :$30.
				app_stat :$1.
				co_app_stat :$1.
				mkt_ar :$3.
				nbrhd_cd :10.
				public_lnd :$1.
				tax_auth_cd :$5.
				twn :$3.
				rng :$3.
				sec :$3.
				census_bk :16.
				phy_addr1 :$40.
				phy_addr2 :$40.
				phy_city :$40.
				phy_zipcd :$5.
				alt_key :$26.
				ass_trnsfr_fg :1.
				prev_hmstd_own :2.
				ass_dif_trns :12.
				cono_prv_hm :2.
				parcel_id_prv_hmstd :$26.
				yr_val_trnsf :4.
				%do i=1 %to 9;
					exmpt_0&i :12. %end;
				%do i=10 %to 46;
					exmpt_&i :12. %end;
				exmpt_80 :12.
				exmpt_81 :12.
				exmpt_82 :12.
				seq_no :7.
				rs_id :$4.
				mp_id :$8.
				state_par_id :$18.
				spc_cir_cd :1.
				spc_cir_yr :4.
				spc_cir_txt :$50.;
		run;
	%end;
%mend;
%massimport;

/*Append for FDOR DB*/

%macro append;
data fdor;
set
	%do i=11 %to 77;
		_&i %end;;
run;
%mend;
%append;

/*Save to directory*/

data tax.fdor;
set fdor;
run;


/*Create county-level directory*/
libname taxco "C:\Users\ks24s\Documents\TaxCo";

/* Set Work */
data fdor;
set tax.fdor;
run;

/* Loop to county-level directory */

%macro countyloop;
%do co=11 %to 77;
data _&co.;
set fdor;
if co_no=&co.;
run;
%end;
%mend;
%countyloop;
%macro set;
%do co=11 %to 77;
	data taxco._&co.;
		set _&co.;
run;
%end;
%mend;
%set;


/*******************************
II. Primary Analytical Framework
*******************************/


/*Import/set millage rates*/

/*These millage rates are county-level and include only the sum of county & school district operating & debt*/
/*service mills. They are already divided by 1,000*/

proc import datafile="<path>\MillRatesSAS.xlsx"
	out=mill
	dbms=xlsx
	replace;
run;
data tax.mill;
set mill;
run;
data mill;
set tax.mill;
run;

/* Total property revenue by county */

%macro revtotals;
%do co=11 %to 77;
proc sql;
create table corev&co as select sum(nsd_sum,sd_sum) as corevsum from
	(select sum(r.tv_nsd*m.millrate) as nsd_sum, sum(r.tv_sd*m.s_millrate) as sd_sum
				from taxco._&co r
				inner join mill m on m.county=r.co_no
				having sum(nsd_sum,sd_sum) gt 0);
%end;
quit;
data rev24co;
set %do co=11 %to 77; corev&co %end;;
run;
%mend;
%revtotals;

/* County totals under real property exemption */

%macro rlevy;
proc sql;
	%do co=11 %to 77;
		create table rtotal&co as select sum(nsd_levy,sd_levy) as rtotal from
			(select
			sum(nsdex*m.millrate) as nsd_levy,
			sum(sdex*m.s_millrate) as sd_levy
			from
				(select
				sum(r.tv_nsd,-100000) as nsdex,
				sum(r.tv_sd,-100000) as sdex,
				m.millrate,
				m.s_millrate
					from taxco._&co r
					inner join mill m on m.county=r.co_no
					having sum(nsdex,sdex) gt 0));
	%end;
quit;
data rlevyxlsx;
set %do co=11 %to 77;rtotal&co %end;;
run;
%mend;
%rlevy;

/*250k senior exemption*/

/*Matching age to property requires greater resources than publicly available data.*/
/*An estimate is constructed instead*/

/*Senior homeowners by county*/

proc import datafile="<path>\CensusTableEstimates.xlsx"
	out=census
	dbms=xlsx
	replace;
	sheet='Data';
run;

/*Margin of error adjustments to reflect county population increases since 2023 ACS*/

data census;
set census;
if co_no=14 then total=total+451;
if co_no=72 then total=total+399;
if co_no=28 then total=total+1111;
if co_no=65 then total=total+1556;
if co_no=66 then total=total+1702;
if co_no=70 then total=total+1102;
if co_no=75 then total=total+464;
run;

/*Acquiring county take-up rates for current homestead exemption directly from FDOR*/

%macro tu;
proc sql;
%do co=11 %to 77;
create table tu&co as select
/*	This line symmetrically scales the take-up distribution to a 92% average to reflect increased*/
/*	take-up from a new and large policy, per Ihlanfeldt & Rodgers, 2022. Counties with a below-real*/
/*  population estimate will result in take-up rates over 100%*/
	n.*, e.e as exmpt format=comma12., (e.e/n.total)*(.92/.8742) as tu
	from census n,
		(select count(*) as e from taxco._&co
			where exmpt_01 is not null
				and exmpt_01 ne 0) e
	where n.co_no=&co;
%end;
quit;
data tu;
set
	%do co=11 %to 77;
	tu&co %end;;
run;
%mend;
%tu;

/*Constructing an indicator for seniors that will have a $0 taxable value after new exemption*/
/*Ratio applied as a modifier to not overestimate dollar-value revenue loss*/

%macro zero_rate;
%do co=11 %to 77;
data flag&co;
set taxco._&co;
if exmpt_01 ne 0
	and exmpt_01 ne .;
tv=sum(tv_nsd,tv_sd);
if sum(tv,-500000)<=0 then z=1;
	else z=0;
run;
proc sql;
create table z&co as select
/*	Zero-ratio by county*/
	sum(z)/count(*) as zr from flag&co;
quit;
%end;
data zr;
set %do co=11 %to 77; z&co %end;;
run;
%mend;
%zero_rate; 

/*Simply pulling in a name column*/

proc import datafile=
"<path>\
millage_taxes_levied - Copy.xlsx"
out=names
dbms=xlsx
replace;
sheet='Millage Rates';
range='A:A';
getnames=yes;
run;
data names(rename=(county=name));
set names;
run;

/*Merge pieces*/

data rev_loss;
merge names mill tu zr rlevyxlsx rev24co;
run;

/*Full RevLoss Calculations*/

/*Take-up and inverse zero-rates are fractional modifiers applied to senior homeowners estimates to minimize*/
/*overestimation of revenue loss from the $250k senior exemption*/

data rev_loss
(drop=county millrate s_millrate sr_nsd sr_sd);
set rev_loss;
if tu>=1 then tu=.99;
rloss=rtotal-corevsum;
sr_nsd=seniors*-250000*millrate*tu*(1-zr);
sr_sd=seniors*-250000*s_millrate*tu*(1-zr);
srloss=sr_nsd+sr_sd;
total_loss=rloss+srloss;
new_rev=corevsum+total_loss;
/*Name changes for compatibility with other target datasets*/
/*Care must be taken with Miami-Dade since it is simply referred to as 'Dade' in the FDOR database and will
sort improperly in some cases*/
if name="Dade" then name="Miami-Dade";
if name="Orange1" then name="Orange";
if name="Osceola1" then name="Osceola";
format 
rtotal comma16.
corevsum comma16.
rloss comma16.
srloss comma16.
total_loss comma16.
new_rev comma16.;
run;
proc sort data=rev_loss;
by name;
run;

/*Set to directory*/
data tax.rev_loss;
set rev_loss;
run;

/*Export*/
ods excel file="<path>\rev_loss1.xlsx";
ods excel options(sheet_name="County Statistics");
proc sql;
select
name label="County",
total label="Total Homeowners",
exmpt label="Total Homestead Exemptions",
seniors label="Senior Homeowners",
tu format=percent8.2 label="Exemption Take-Up Rate",
zr format=percent8.2 label="Probability New Taxable Value is Zero",
rloss format=comma16. label="Real Property Exemption Loss",
srloss format=comma16. label="Senior Homestead Exemption Loss",
corevsum format=comma16. label="County Property Tax Revenue in 2024",
total_loss format=comma16. label="Policy Total Loss",
new_rev format=comma16. label="County Property Tax Revenue with Policy"
from rev_loss;
ods excel options(sheet_name="Statewide Totals");
select 
sum(corevsum) format=comma16. label="All County Property Tax Revenue, 2024",
sum(total_loss) format=comma16. label="Total Loss from Exemptions",
sum(new_rev) format=comma16. label="All County Property Tax Revenue with Policy"
	from rev_loss;
quit;
ods excel close;

/*A 'Master Table' was constructed in Excel with calculated county discretionary sales surtax increases
from FL EDR data as a form of revenue replacement. This constitutes a county's 'Total Revenue' for the 
purpose of the analysis. The revenue deficits are derived from this table*/

/*This calculates the needed millage rate increase for counties that cannot cover the loss with a surtax*/
/*increase*/
proc import datafile="<path>\MasterTable.xlsx"
out=MasterTable
dbms=xlsx
replace;
range="County Statistics$A2:0";
getnames=no;
run;
data mastertable;
set mastertable;
if a="Miami-Dade" then a="Dade";
run;
proc sort data=mastertable;
by a;
run;
data mill(rename=(county=co_no));
set mill;
run;
data mastertable(drop=co_no);
merge mastertable mill;
scaling_factor=(m-ab)/m;
m3=millrate*scaling_factor;
m4=s_millrate*scaling_factor;
total_increase=1-(sum(millrate,s_millrate)/sum(m3,m4));
if a="Dade" then a="Miami-Dade";
run;
proc sort data=mastertable;
by a;
run;
/*Export columns*/
ods excel file="<path>\MasterTable2.xlsx";
proc print data=mastertable noobs;
var scaling_factor m3 m4 total_increase;
run;
ods excel close;

/*How many homes have $0 taxable value under baseline $100k real property exemption*/

%macro rz;
proc sql;
%do co=11 %to 77;
create table rz&co as select count(*) as rz from
				(select
				sum(tv_nsd,-100000) as nsdex,
				sum(tv_sd,-100000) as sdex
					from taxco._&co
					where (dor_uc between 1 and 2) or (dor_uc between 4 and 5) 
						or (dor_uc between 8 and 9) 
					having sum(nsdex,sdex)<=0);
%end;
quit;
data rz;
set %do co=11 %to 77; rz&co %end;;
run;
proc sql;
%do co=11 %to 77;
create table n&co as select count(*) as n from
					taxco._&co
					where (dor_uc between 1 and 2) or (dor_uc between 4 and 5) 
						or (dor_uc between 8 and 9);
%end;
quit;
data n;
set %do co=11 %to 77; n&co %end;;
run;
%mend;
%rz;
data new_z;
merge rz n;
new_zr=rz/n;
run;
proc print data=new_z;
run;

/*This is the actual, statewide, minimum proportion of nontaxable homes under the real property exemption*/
proc sql;
select sum(rz)/sum(n) format=percent8.2 from new_z;
quit;

/*Export minimum nontaxable column*/
ods excel file="<path>\nzr.xlsx";
proc print data=new_z;
var new_zr;
run;
ods excel close;

/*Millrate adjustments needed with no sales surtax increase*/

proc import datafile="<path>\MasterTable4.xlsx"
out=MasterTable
dbms=xlsx
replace;
range="County Statistics$A2:0";
getnames=no;
run;
data mastertable(drop=ag ah rename=(m3=new_county m4=new_school));
set mastertable;
scaling_factor=(n-m)/n;
m3=ac*scaling_factor;
m4=ad*scaling_factor;
total_mill=sum(m3,m4);
format total_mill percent6.;
run;
proc print data=mastertable;
var a scaling_factor new_county new_school total_mill;
run;
ods excel file="<path>\MasterTable2.xlsx";
proc print data=mastertable noobs;
var a ad scaling_factor new_county new_school total_mill;
run;
ods excel close;


/**********************
III. Demographic Statistics
***********************/

/*ACS IPUMS data*/

libname acs "<path>\ACS";
data agerace;
set acs.agerace;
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

/*Export*/
ods excel file="C:\Users\ks24s\OneDrive - Florida State University\Applied Project\Data\ACS\agerace.xlsx";
proc print data=stats noobs;
run;
ods excel close;

/****************
IV. Appendices
****************/

proc import datafile="<path>\MasterTable4.xlsx"
	out=mt
	dbms=xlsx
	replace;
	range="County Statistics$A2:0";
	getnames=no;
run;
data mt;
set mt;
q=q*.01;
r=r*.01;
run;
data mt(rename=(n=rev24));
set mt;
format
	e comma16.
	f comma16.
	g comma16.
	h percent6.
	j dollar20.
	k dollar20.
	l dollar20.
	m dollar20.
	n dollar20.
	q percent8.1
	r percent8.1
	s dollar20.
	nst percent8.2
	w dollar20.
	y dollar20.
	x dollar20.
	y dollar20.
	aj percent8.2;
run;

/*Consumer expenditure calculations from Excel. Data from the Census & BLS*/
/*Used to estimate increase consumer expenditures from sales surtax hikes*/
proc import datafile="<path>\consumer_increase.xlsx"
	out=cex
	dbms=xlsx
	replace;
run;
proc contents data=cex varnum noprint;
run;
data cex;
set cex;
drop o;
run;
data mtr;
merge mt cex;
format increase dollar8.;
run;

/*Population Statistics*/

ods pdf file="<path>\PopulationLossStatistics.pdf" 
	style=journal notoc;
options orientation=portrait center nodate nonumber;
ods escapechar='^';
title "^S={font_face='Times New Roman' font_size=14pt font_weight=bold font_style=roman color=black}
Appendix E: County Homeowner Statistics";
proc report data=mtr style(header)=[just=left font_face='Times New Roman']
	style(column)=[font_face='Times New Roman']
	style(report)=[bordercolor=black borderwidth=1px rules=all frame=box];
columns b e f g p h;
define b /"County";
define e /"Estimated Homeowners";
define f /"Total Homestead Exemptions";
define g /"Estimated Homeowners 64y.o.<";
define p /"Sr. Homeowner Ratio";
define h /"Adjusted Exemption Take-Up Rate";
run;
title;

/*Revenue Loss Statistics*/

title "^S={font_face='Times New Roman' font_size=14pt font_weight=bold font_style=roman color=black}
Appendix F: County Policy Revenue Loss Statistics";
proc report data=mtr style(header)=[just=left font_face='Times New Roman']
	 style(column)=[font_face='Times New Roman']
	 style(report)=[bordercolor=black borderwidth=1px rules=all frame=box];
columns b j k l m rev24 o;
define b /"County";
define j /"Real Property Exemption Loss";
define k /"Sr. Homestead Exemption Loss";
define l /"Pre: Property Revenue";
define m /"Total Property Loss";
define rev24 /"Post: Property Revenue";
define o /"Pct Loss";
run;
title;

/*Surtax Statistics*/

ods pdf close;
ods pdf file="<path>\SurtaxStatistics.pdf" 
	style=journal notoc;
options orientation=landscape center nodate nonumber;
ods escapechar='^';
title  "^S={font_face='Times New Roman' font_size=14pt font_weight=bold font_style=roman color=black}
Appendix K: County Surtax Policy Statistics";
proc report data=mtr style(header)=[just=left font_face='Times New Roman']
	style(column)=[font_face='Times New Roman']
	style(report)=[bordercolor=black borderwidth=1px rules=all frame=box];
columns b l q s w m r x y aj increase;
define b /"County";
define l /"Pre: Property Revenue";
define q /"Utilized Sales Surtax Rate";
define s /"Realized Sales Tax Revenue";
define w /"Sum of Sales & Property Tax Revenue";
define m /"Total Property Loss";
define r /"Maximum Potential Sales Surtax Rate";
define x /"Revenue Remainder at Max Legal Sales Surtax Rate";
define y /"Revenue Remainder at 3.5% Sales Surtax";
define aj /"Needed Millrate Hike";
define increase /"Expected Increase in Annual Consumer Tax Expenditure";
run;
title;
ods pdf close;

/*Proportions of homeowners paying more on property tax bill under $100k baselines exemption
using millrate-only and hybrid replacement strategies*/

data mtt;
set mt;
scale=l/n;
m3=scale*ac;
m4=scale*ad;
run;
%macro paymore2;
proc sql;
%do co=11 %to 77;
create table pm2&co as
select count(*) as more from
(select sum(c.tv_nsd*mtt.ac,c.tv_sd*mtt.ad) as levy,
sum(sum(c.tv_nsd,-100000)*mtt.m3,sum(c.tv_sd,-100000)*mtt.m4) as newlevy
from taxco._&co c
inner join mtt on mtt.a=c.co_no
where (c.dor_uc between 1 and 2) or (c.dor_uc between 4 and 5) or (c.dor_uc between 8 and 9))
where newlevy>levy;
create table n2&co as select count(*) as n from taxco._&co where
	(dor_uc between 1 and 2) or (dor_uc between 4 and 5) or (dor_uc between 8 and 9);
%end;
quit;
data pm2;
set %do co=11 %to 77;pm2&co %end;;
run;
quit;
data n2;
set %do co=11 %to 77;n2&co %end;;
run;
%mend;
%paymore2;
data millonly;
merge pm2 n2;
paymore=more/n;
run;
proc print data=millonly;
run;
libname fdor "<path>";
data fdor.millonly;
set millonly;
run;
%macro paymore;
proc sql;
%do co=11 %to 77;
create table pm&co as
select count(*) as more from
(select sum(c.tv_nsd*mt.ac,c.tv_sd*mt.ad) as levy,
sum(sum(c.tv_nsd,-100000)*mt.ag,sum(c.tv_sd,-100000)*mt.ah) as newlevy
from taxco._&co c
inner join mt on mt.a=c.co_no
where
(c.dor_uc between 1 and 2) or (c.dor_uc between 4 and 5) or (c.dor_uc between 8 and 9))
where newlevy>levy;
%end;
quit;
data pm;
set %do co=11 %to 77;pm&co %end;;
run;
%mend;
%paymore;
data hybrid;
merge pm n2;
paymore_h=more/n;
run;
data hybrid(keep=b paymore_h rename=(paymore_h=pct_paymore_hybrid));
merge mt hybrid;
format paymore_h percent6.;
run;
data millonly(keep=b paymore rename=(paymore=pct_paymore_millonly));
merge mt millonly;
format paymore percent6.;
run;
proc transpose data=hybrid out=hybridtx name=b;
id b;
var pct_paymore_hybrid;
run;
proc transpose data=millonly out=millonlytx name=b;
id b;
var pct_paymore_millonly;
run;
data millonlytx;
set millonlytx;
drop b;
run;
data hybridtx;
set hybridtx;
drop b;
run;
ods excel file="<path>\HybridOnlyPayMore.xlsx";
proc print data=hybridtx noobs;
run;
ods excel close;
ods excel file="<path>\MillOnlyPayMore.xlsx";
proc print data=millonlytx noobs;
run;
ods excel close;
ods pdf startpage=never file="<path>\HybridPayMore.pdf" 
	style=journal notoc;
options orientation=landscape center nodate nonumber;
ods escapechar='^';
title "^S={font_face='Times New Roman' font_size=14pt font_weight=bold font_style=roman color=black}
Appendix I: Post-Policy Homeowners Paying More Property Tax With & Without Surtax Hikes";
/*Paymore Millrate-Only*/
ods pdf text=
"^S={font_size=14pt font_weight=bold font_face='Times New Roman' font_style=roman color=black}
Millrate Strategy: Share of Homeowners Paying More Post-$100k Exemption";
proc print data=millonlytx noobs;
run;
/*Paymore Hybrid*/
ods pdf text=
"^S={font_size=14pt font_weight=bold font_face='Times New Roman' font_style=roman color=black}
Hybrid Strategy: Share of Homeowners Paying More Post-$100k Exemption";
proc print data=hybridtx noobs;
run;
title;
ods pdf close;
/*Hybrid Statewide Average*/
proc sql;
select avg(pct_paymore_hybrid) format=percent6. from hybrid;
quit;

/*Millage rate increases with and without sales tax*/

data mt(rename=(b=County));
set mt;
mscale=l/n;
m3=mscale*ac;
m4=mscale*ad;
minc=1-(sum(ac,ad)/sum(m3,m4));
run;
data millstats(keep=county ac ad m3 m4 minc pct_paymore_millonly ag ah aj ak);
merge mt fdor.millonly;
run;
data millstats2;
retain county ac ad m3 m4 minc pct_paymore_millonly ag ah aj ak;
set millstats;
label
	County ="County"
	ac ="Pre: County Millrate"
	ad ="Pre: School Millrate"
	m3 ="Post: County Millrate"
	m4 ="Post: School Millrate"
	minc ="Pct Increase" 
	pct_paymore_millonly ="Pct Homeowners Paying More Prop. Tax"
	ag ="Post: County Millrate"
	ah ="Post: School Millrate"
	aj ="Pct Increase"
	ak ="Pct Homeowners Paying More Prop. Tax";
format
	minc percent6.
	aj percent6.
	ak percent6.;
run;
ods pdf file="<path>\MillStats.pdf" 
	style=journal notoc;
options orientation=portrait center nodate nonumber;
ods escapechar='^';
/*Millrates only*/
title "^S={font_face='Times New Roman' font_size=14pt font_weight=bold font_style=roman color=black}
Appendix G: Millage Rate Statistics Under Millrate-Only Strategy";
proc report data=millstats2 style(header)=[just=left font_face='Times New Roman']
	style(column)=[font_face='Times New Roman']
	style(report)=[bordercolor=black borderwidth=1px rules=all frame=box];
  column county ac ad m3 m4 minc pct_paymore_millonly;
  define county / "County";
  define ac    / "Pre: County Millrate";
  define ad / "Pre: School Millrate";
  define m3 / "Post: County Millrate";
  define m4 / "Post: School Millrate";
  define minc / "Pct Increase";
  define pct_paymore_millonly / "Pct Homeowners Paying More Prop. Tax";
run;
title;
/*Hybrid*/
title "^S={font_face='Times New Roman' font_size=14pt font_weight=bold font_style=roman color=black}
Appendix H: Millage Rate Statistics Under Hybrid Strategy";
proc report data=millstats2 style(header)=[just=left];
  column county ac ad ag ah aj ak;
  define county / "County";
  define ac    / "Pre: County Millrate";
  define ad / "Pre: School Millrate";
  define ag / "Post: County Millrate";
  define ah / "Post: School Millrate";
  define aj / "Pct Increase";
  define ak / "Pct Homeowners Paying More Prop. Tax";
run;
ods pdf close;

/*proc printto;*/
/*run;*/
