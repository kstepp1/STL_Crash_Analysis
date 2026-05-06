%Kennedy Stepp and Benjamin Verdigets
load('stl_crash_data.mat');
data = car_crash_data;
% Menu
userSelection = 0;
while userSelection ~= 5
  userSelection = menu('Crash Data Analysis', ...
      'Location Data', ...
      'Time of Day Data', ...
      'Injury Severity', ...
      'Age Groups', ...
      'Quit');

if userSelection == 1
% Section 1: Where
%=======================================================================
data = car_crash_data;
%Note: vars for data are Person_Type, Age, ...
%Person_City_State, Injury, Safety_Device, Date, ...
%Time, and Location

loc = data.Location;
%find unique locations
[uniq, jj, kk] = unique(loc);

%count their frequency
freq = accumarray(kk,1);

%make a structure with location and frequency
freq_loc = struct('cloc', uniq, 'count', num2cell(freq));

%find the max
C = vertcat(freq_loc.count);
[cmax, idx] = max(C);

%disp results
fprintf('%d crashes happened at %s\n', cmax, freq_loc(idx).cloc)

elseif userSelection == 2
% Section 2: Time of Day
%=======================================================================
raw_time =data.Time;
%12 hr time to 24 hr
new_raw = datestr(datenum(raw_time,'HH:MM AM'),'HH:MM');
%Just the hours
new_raw_2 = datestr(new_raw, 'HH');
hour_of_day = str2num(new_raw_2);

% Creates 24 bins, one per hour — edges 0,1,2,...,24
edges = 0:1:24;

% Counts how many crashes fall into each hour bin
hour_counts = histcounts(hour_of_day, edges);

% max() returns both the highest count and its position in the array
% peak_hour_idx is 1-based, so subtract 1 to get the actual hour (0-23)
[max_hour_count, peak_hour_idx] = max(hour_counts);
peak_hour = peak_hour_idx - 1;

fprintf('Most crashes occur at %d:00 with %d crashes\n', peak_hour, max_hour_count);

figure;

% 'FaceColor','flat' enables per-bar coloring through CData below
b = bar(0:23, hour_counts, 'FaceColor', 'flat');

% repmat copies the blue RGB row 24 times — one row of color per bar
b.CData = repmat([0.25 0.35 0.69], 24, 1);

% Overwrites just the peak bar's color row with red
b.CData(peak_hour_idx, :) = [0.91 0.27 0.27];

xlabel('Hour of Day (24-hr)')
ylabel('Number of Crashes')
title('Crashes by Hour of Day')
xticks(0:2:23)

elseif userSelection == 3
%========================================================================
% Section 3: Injury Severity
data = car_crash_data;
%Note: vars for data are Person_Type, Age, ...
%Person_City_State, Injury, Safety_Device, Date, ...
%Time, and Location

inj = data.Injury;
sdev = data.Safety_Device;

%find unique injuries
[uniq, jj, kk] = unique(inj);

%count their frequency
freq = accumarray(kk,1);

%make a structure with injury and frequency
freq_inj = struct('cinj', uniq, 'count', num2cell(freq));

%common degree of injury
%disp injury stats
for i = 1:length(freq_inj)
   fprintf('%d of %s severity\n', ...
       freq_inj(i).count, freq_inj(i).cinj);
end
fprintf('\n');

%compile injury vs safety device
G_table = groupcounts(data, ["Injury", "Safety_Device"], "IncludeEmptyGroups",true);
G = table2struct(G_table);
sdev_percent = zeros(20,1);

%Add a column that counts the % of a given
%injury category's safety device usage
for j = 1:length(freq_inj)
   a = (1+(j-1)*4);
   b = 4*j;
   for k = a:b
       x = (G(k).GroupCount)/(freq_inj(j).count);
       sdev_percent(k) = x*100;
   end
end

%add the previous percentage to G
for q = 1:numel(G)
   G(q).safe_dev_percent = sdev_percent(q);
end
%New struct for the bar chart
newG = struct;
for k=1:length(freq_inj)
   newG(k).INJ =  G(4*k).Injury;
   newG(k).EXEMPT = G(1+(k-1)*4).GroupCount;
   newG(k).EXEMPT_percent =  G(1+(k-1)*4).safe_dev_percent;
   newG(k).NO = G(2+(k-1)*4).GroupCount;
   newG(k).NO_percent = G(2+(k-1)*4).safe_dev_percent;
   newG(k).UNKNOWN = G(3+(k-1)*4).GroupCount;
   newG(k).UNKNOWN_percent =  G(3+(k-1)*4).safe_dev_percent ;
   newG(k).YES = G(4*k).GroupCount;
   newG(k).YES_percent = G(4*k).safe_dev_percent ;
end

%print results for inj vs safe_dev
for i = 1:length(G)
   fprintf('%.0f%% of %s severity had %s for safety device usage \n', ...
       G(i).safe_dev_percent, G(i).Injury, G(i).Safety_Device)
  
end
fprintf('\n');

% Section 3: Injuty Severity
%===============================================

%graph for # of injuries
subplot(1,2,1)
x1 = {freq_inj.cinj};
y1 = [freq_inj.count];
b = bar(x1,y1, 'FaceColor', 'flat');
title('Count per Injury Severity')
my_colors = ["#081f52" "#405ab0" "#5a30b0" "#3089b0" "#312496"];
Bc = colororder(my_colors);
b.CData = Bc(1:numel(y1), :);

subplot(1,2,2)
%graph for safety device usage percentage per injury
x2={newG.INJ};
y2 = [newG.EXEMPT_percent; newG.NO_percent; newG.UNKNOWN_percent; newG.YES_percent];
safe_dev_graph = bar(x2, y2, 0.5, 'stack');
title('Safety Device Usage % per Injury Severity')
colororder('reef')
legend('Exempt', 'No', 'Unknown', 'Yes')

%find the max
C = vertcat(freq_inj.count);
[cmax, idx] = max(C);

%disp results
fprintf('%d of %s severity was most common\n', ...
   cmax, freq_inj(idx).cinj);

elseif userSelection == 4
% Section 4: Age Groups
%=======================================================================
data = car_crash_data;
age = data.Age;

% .5 offsets ensure boundary ages (e.g. 14 vs 15) fall into the correct bin
% without .5, histcounts would ambiguously assign boundary values
bin_edges = [0, 14.5, 20.5, 25.5, 30.5, 35.5, 40.5, 45.5, ...
             50.5, 55.5, 60.5, 65.5, Inf];

age_labels = {'<=14','15-20','21-25','26-30','31-35','36-40', ...
              '41-45','46-50','51-55','56-60','61-65','66+','Unknown'};

% isnan() finds rows where age was not recorded
% ~ flips it to a mask of valid (known) ages only
known_mask = ~isnan(age);

% Only bins the known ages — NaN values would cause histcounts to error
age_counts = histcounts(age(known_mask), bin_edges);

% Counts the NaN rows separately so they can be shown as their own group
unknown_count = sum(isnan(age));

% Joins the 12 numeric group counts and the unknown count into one array
all_age_counts = [age_counts, unknown_count];

fprintf('\nCrash Involvement by MSHP Age Group:\n')
for i = 1:length(age_labels)
    fprintf('  %s: %d\n', age_labels{i}, all_age_counts(i));
end

[max_age_count, peak_age_idx] = max(all_age_counts);
fprintf('\nMost involved age group: %s with %d individuals\n', ...
    age_labels{peak_age_idx}, max_age_count);

figure;
bar(all_age_counts, 'FaceColor', '#405ab0');
title('Crash Involvement by MSHP Age Group')
xlabel('Age Group')
ylabel('Number of Individuals Involved')
xticks(1:13)
xticklabels(age_labels)

% Rotates x-axis labels 45 degrees so 13 group names don't overlap
xtickangle(45)

elseif userSelection == 5
    fprintf('Exiting program.\n');
end

end