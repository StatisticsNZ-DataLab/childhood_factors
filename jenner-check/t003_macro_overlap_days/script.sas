/* the macro below is copied from tsy-chhd/cyf-rules-macros.sas */
%macro overlap_days(start1,end1,start2,end2,days);

* four cases where there is some overlap: 
spell2 is within spell1 
spell2 finishes after spell1 
spell1 is within spell2 
spell1 starts after spell2 ;
if not ((&end1.<&start2.) or (&start1.>&end2.)) then do;
   if (&start1. <= &start2.) and  (&end1. >= (&end2.)) then &days.=(&end2.-&start2.)+1;
   else if (&start1. <= &start2.) and  (&end1. <= (&end2.)) then &days.=(&end1.-&start2.)+1;
   else if (&start1. >= &start2.) and  (&end1. <= (&end2.)) then &days.=(&end1.-&start1.)+1;
   else if (&start1. >= &start2.) and  (&end1. >= (&end2.)) then &days.=(&end2.-&start1.)+1;
end;
else  &days.=0;
%mend;



/* caller: mock pairs of spells */
data spells;
	input start1 :date9. end1 :date9. start2 :date9. end2 :date9.;
	format start1 end1 start2 end2 date9.;
	datalines;
01JAN2010 31DEC2010 01JUN2010 30JUN2010
01JAN2010 30JUN2010 01MAR2010 31DEC2010
01MAR2010 31DEC2010 01JAN2010 30JUN2010
01JUL2010 31DEC2010 01JAN2010 30JUN2010
01JAN2010 31DEC2010 01JAN2010 31DEC2010
;
run;

data overlaps;
	set spells;
	%overlap_days(start1,end1,start2,end2,days);
run;

proc print data=overlaps;
run;
