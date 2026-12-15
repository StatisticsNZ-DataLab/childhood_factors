/* mock inputs standing in for spine3 and the DIA / DOL extracts the original builds with SQL */
data spine3;
	do snz_uid=1 to 20;
		ageat31Dec2014 = mod(snz_uid*3, 26);
		output;
	end;
run;

data births;
	do snz_uid=1 to 20 by 2;
		output;
	end;
run;

data res;
	do snz_uid=2 to 20 by 6;
		output;
	end;
	do snz_uid=1 to 5 by 4;
		output;
	end;
run;

proc sort data=res;
	by snz_uid;
run;

data nonresidents;
	do snz_uid=3 to 20 by 3;
		do k=1 to 2;
			decision_date = '01Jan2005'd + snz_uid*100 + k*50;
			stream = choosec(mod(snz_uid+k,3)+1, 'Student', 'Work', 'Visitor');
			output;
		end;
	end;
	format decision_date date9.;
	drop k;
run;


data nonres;
	set nonresidents;
	by snz_uid decision_date;

	if first.snz_uid;
run;

**Create visa status indicators;
**NOTE the three populations overlap even though people who were born in NZ shouldn't have to apply for perm or temp visas;
**In reality some do;
data spine4;
	merge spine3(in=a) births(in=b keep=snz_uid) res(in=c keep=snz_uid) nonres(in=d keep=snz_uid );
	by snz_uid;

	if a;

	if b then
		birth=1;
	else birth=0;

	if c and not b then
		permres=1;
	else permres=0;

	if d and not b and not c then
		tempres=1;
	else tempres=0;

	if birth=1 then
		status=1;
	else if permres=1 then
		status=2;
	else if tempres=1 then
		status=3;
	else status=4;
run;

proc format;
	value status
		1='NZborn'
		2='PermRes'
		3='Tempres'
		4='Other';
run;

proc freq data=spine4;
	tables ageat31Dec2014*status /nofreq nocol nopercent missing;
	format status status.;
run;

**There are more people with 'other' status in the cohorts that were born in 1989-1996
  before the visa records began, as we would expect;

****Now drop the temporary residents;
data spine4;
	merge spine3(in=a) births(in=b keep=snz_uid) res(in=c keep=snz_uid) nonres(in=d keep=snz_uid );
	by snz_uid;

	if a;

	if b then
		birth=1;
	else birth=0;

	if c and not b then
		permres=1;
	else permres=0;

	if d and not b and not c then
		tempres=1;
	else tempres=0;

	if birth=1 then
		status=1;
	else if permres=1 then
		status=2;
	else if tempres=1 then
		status=3;
	else status=4;

	if status~=3 then
		output;
run;

proc freq data=spine4;
	tables birth permres tempres status /missing;
run;
