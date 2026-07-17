/* Adapted from "FL HJR1369 2024 Policy Analysis.sas", Section I: FDOR Database Import --
   the %massimport / %append / %countyloop macro chain that reads per-county FDOR tax-roll
   extracts, appends them into one statewide table, then splits back out by county code
   (co_no) into per-county work tables. The source drives %massimport from a Windows
   "dir /b" pipe over a folder of ~67 fixed-layout delimited files (one per county) with a
   ~150-column INPUT statement; this bundle keeps the same delimited-read style (dsd
   firstobs=2) and the append-then-split-by-co_no macro structure, but substitutes two
   small inline county extracts (_11/_12) carrying only the columns this analysis actually
   consumes downstream (co_no, parcel_id, dor_uc, tv_nsd, tv_sd, exmpt_01), in place of the
   directory pipe and the full ~150-column FDOR layout. */

/* Two mock per-county extracts, standing in for the %massimport macro's per-file INPUT
   (same delimited/firstobs style, reduced column list) */
data _11;
	infile datalines dlm=',' dsd firstobs=1;
	input
		co_no :2.
		parcel_id :$10.
		dor_uc :3.
		tv_nsd :12.
		tv_sd :12.
		exmpt_01 :12.;
	datalines;
11,0001-000-0010,001,185000,190000,0
11,0001-000-0020,002,260000,265000,25000
11,0001-000-0030,004,95000,98000,.
;
run;

data _12;
	infile datalines dlm=',' dsd firstobs=1;
	input
		co_no :2.
		parcel_id :$10.
		dor_uc :3.
		tv_nsd :12.
		tv_sd :12.
		exmpt_01 :12.;
	datalines;
12,0002-000-0010,001,220000,225000,25000
12,0002-000-0020,008,340000,345000,.
;
run;

/*Append for FDOR DB, same as the source's %append macro*/

%macro append;
data fdor;
set
	_11
	_12
	;
run;
%mend;
%append;

/*Loop to county-level directory, same structure as the source's %countyloop*/

%macro countyloop;
%do co=11 %to 12;
data _co&co.;
set fdor;
if co_no=&co.;
run;
%end;
%mend;
%countyloop;

proc print data=_co11 noobs;
run;
proc print data=_co12 noobs;
run;

proc sql noprint;
select count(*) into :n11 from _co11;
select count(*) into :n12 from _co12;
quit;
%put NOTE: county 11 has &n11 parcels, county 12 has &n12 parcels after split.;
