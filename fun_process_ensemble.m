function [] = fun_process_ensemble(s_in)
%
%   ***********************************************************************
%   *** fun_process_ensemble **********************************************
%   ***********************************************************************
%
%   DUM_ENSEMBLE == ensemble name 
%   (omitting the numerical code of individual ensemble members)
%   e.g. for the 2x3 (6 member) ensemble:
%   run00,run01,run02,run10,run11,run12
%   >> fun_process_ensemble_2d('run',9999.5,'myensemble')
%   DUM_YEAR == year of model data to extract
%   DUM_NAME == name to assign to the output files
%               (which could be different to and more meaningful than
%                e.g. DUM_ENSEMBLE)
%
%   NOTE: you must add a path ('addpath') the location of plot_2dgridded2
%         (in muffindata folder) if it is not already present in the same
%         directory in whcih you are running fun_process_ensemble_2d
%   NOTE: if you process time-slice (netCDF) data of the ensemble analysis,
%         you must add a path to the location of the muffinplot folder
%
%   NOTE: You need to EDIT this file to make it work ...
%         and ADD code inbetween the indicated marker lines:
% \/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/
% /\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\
%
%   For the selection of variables to extract and plot/analyse, 
%   some commond examples are given below
%   NOTE: these must be (uncommented and) copy-pasted in the appropriate 
%         section of the code
% 
%   EXAMPLE time-series:
%
%   m = m+1;
%   data(m).title    = 'atmopsheric pCO2';
%   data(m).dataname = 'atm_pCO2';
%   data(m).datacol  = 3;
%   data(m).scale    = 1.0E6;
%   data(m).dataunit = 'pCO_2 (ppm)';
%   data(m).minmax   = [180 280];
%   m = m+1;
%   data(m).title    = 'atmopsheric pCO2 d13C';
%   data(m).dataname = 'atm_pCO2_13C';
%   data(m).datacol  = 3;
%   data(m).scale    = 1.0;
%   data(m).dataunit = 'pCO_2 \delta^{13}C (o/oo)';
%   data(m).minmax   = [-7.0 -6.0];
%   m = m+1;
%   data(m).title    = 'global POC export';
%   data(m).dataname = 'fexport_POC';
%   data(m).datacol  = 2;
%   data(m).scale    = 12.0E-15;
%   data(m).dataunit = 'POC export (PgC yr^{-1})';
%   data(m).minmax   = [6.0 12.0];
%   m = m+1;
%   data(m).title    = 'global mean [O2]';
%   data(m).dataname = 'ocn_O2';
%   data(m).datacol  = 3;
%   data(m).scale    = 1.0E+6;
%   data(m).dataunit = '[O_2] (\mumol kg^{-1})';
%   data(m).minmax   = [120 180];
%   m = m+1;
%   data(m).title    = 'AMOC';
%   data(m).dataname = 'AMOC strength';
%   data(m).datacol  = 0;
%   data(m).scale    = 1.0;
%   data(m).dataunit = 'AMOC (Sv)';
%   data(m).minmax   = [0 20];
%   m = m+1;
%   data(m).title    = 'model skill score of global ocean salinty';
%   data(m).dataname = 'ocn_sal';
%   data(m).datacol  = 0;
%   data(m).scale    = 1.0;
%   data(m).dataunit = 'MSS (n/a)';
%   data(m).minmax   = [0.45 0.55];
%   m = m+1;
%   data(m).title    = 'model skill score of global ocean PO4';
%   data(m).dataname = 'ocn_PO4';
%   data(m).datacol  = 0;
%   data(m).scale    = 1.0;
%   data(m).dataunit = 'MSS (n/a)';
%   data(m).minmax   = [0.6 0.7];
%   m = m+1;
%   data(m).title    = 'model skill score of global ocean O2';
%   data(m).dataname = 'ocn_O2';
%   data(m).datacol  = 0;
%   data(m).scale    = 1.0;
%   data(m).dataunit = 'MSS (n/a)';
%   data(m).minmax   = [0.4 0.6];
% 
%   EXAMPLE time-slices:
%
%   % extract AMOC
%   n = n + 1;
%   str = plot_fields_biogem_3d_i(loc_str_exp,'','ocn_temp','',loc_year,-1,0,['mask_worlg4_Atlantic.dat'],1.0,0.0,30.0,30,'','plot_fields_settings_OPSI_ATL',[loc_str_exp '.MOC.ATL']);
%   loc_data = str.moc_max;
%   data(n).array(y,x) = data(n).scale*loc_data;
%   % extract and compare ocean temperature to observations
%   n = n + 1;
%   str = plot_fields_biogem_3d_k(loc_str_exp,'worlg4.WOA13_Temperature_degC_worlg4.151207.nc','ocn_temp','T',loc_year,1,0,'',1.0,-4.0,4.0,40,'','plot_fields_SETTINGS_ANOM',[loc_str_exp '.temp.AMON']);
%   loc_data = str.statm_m;
%   data(n).array(y,x) = data(n).scale*loc_data;
%   % extract and compare ocean salinity to observations
%   n = n + 1;
%   str = plot_fields_biogem_3d_k(loc_str_exp,'worlg4.WOA13_Salinity_worlg4.151207.nc','ocn_sal','Sa',loc_year,1,0,'',1.0,-2.0,2.0,40,'','plot_fields_SETTINGS_ANOM',[loc_str_exp '.sal.AMON']);
%   loc_data = str.statm_m;
%   data(n).array(y,x) = data(n).scale*loc_data;
%   % extract and compare ocean [PO4] to observations
%   n = n + 1;
%   n_BESTS(1) = n;
%   str = plot_fields_biogem_3d_k(loc_str_exp,'worlg4.WOA13_PO4_molkg-1_worlg4.151208.nc','ocn_PO4','PO4',loc_year,1,0,'',1.0E-6,-0.5,0.5,40,'','plot_fields_SETTINGS_ANOM',[loc_str_exp '.PO4.AMON']);
%   loc_data = str.statm_m;
%   data(n).array(y,x) = data(n).scale*loc_data;
%   % extract and compare ocean [O2] to observations
%   n = n + 1;
%   n_BESTS(2) = n;
%   str = plot_fields_biogem_3d_k(loc_str_exp,'worlg4.WOA13_O2_molkg-1_worlg4.151208.nc','ocn_O2','O2',loc_year,1,0,'',1.0E-6,-20.0,20.0,40,'','plot_fields_SETTINGS_ANOM',[loc_str_exp '.O2.AMON']);
%   loc_data = str.statm_m;
%   data(n).array(y,x) = data(n).scale*loc_data;
%
%   ***********************************************************************
%   *** HISTORY ***********************************************************
%   ***********************************************************************
%
%   26/01/18: CREATED -- DERIVED FROM from fun_process_ensemble_2d
%             and extended to 3D
%             *** VERSION 1.00 ********************************************
%   26/11/01: added time-series plotting
%             *** VERSION 1.01 ********************************************
%
%   ***********************************************************************

% *********************************************************************** %
% *** INITIALIZE PARAMETERS & VARIABLES ********************************* %
% *********************************************************************** %
%
% *** initialize ******************************************************** %
%
% set version!
par_ver = 1.00;
% set function name
str_function = mfilename;
str_function(find(str_function(:)=='_')) = '-';
% get directory listing of ensemble member folders
struct_dir = dir([s_in.str_expdir '/' s_in.str_ensname '*']);
% set date
str_date = [datestr(date,11), datestr(date,5), datestr(date,7)];
% create empty 'best' vector
n_BESTS = [];
% initialize parameter processing count
m = 0;
%
% *** set structure defaults ******************************************** %
%
% check for missing key parameters
loc_flag = false;
if ~isfield(s_in,'str_ensname'),    loc_flag = true; end
if ~isfield(s_in,'year'),           loc_flag = true; end
if (loc_flag)
    disp([' ** ERROR: Key structure variable(s) not defined.']);
    disp([' ']);
    return;
end
% set defaults
if ~isfield(s_in,'str_expdir'),     s_in.str_expdir = 'cgenie_output'; end
if ~isfield(s_in,'str_resdir'),     s_in.str_resdir = 'results'; end
if ~isfield(s_in,'str_archext'),    s_in.str_archext = '.tar.gz'; end
if ~isfield(s_in,'str_tsroot'),     s_in.str_tsroot = 'timeseries'; end
if ~isfield(s_in,'str_tsext'),      s_in.str_tsext = '.txt'; end
if ~isfield(s_in,'str_outname'),    s_in.str_outname = s_in.str_ensname; end
if ~isfield(s_in,'format'),         s_in.format = 'png'; end % saved plot format
if ~isfield(s_in,'plotts'),         s_in.plotts = true; end % plot time-series?
if ~isfield(s_in,'plotsp'),         s_in.plotsp = false; end % plot spectral power?
if ~isfield(s_in,'maxx_perkyr'),    s_in.maxx_perkyr = NaN; end
if ~isfield(s_in,'maxy_power'),     s_in.maxy_power = NaN; end
if ~isfield(s_in,'mints_kyr'),      s_in.mints_kyr = 0.0; end
% filter options
if (~s_in.plotts), s_in.plotps = false; end
%
% *** initialize -- seed axis propoerties ******************************* %
%
% dimensions
xmax=1;
ymax=1;
zmax=1;
% axes
splot.xticks = {''};
splot.yticks = {''};
splot.zticks = {''};
% axis labels
splot.xlabel = '';
splot.ylabel = '';
splot.zlabel = '';
% set possible line styles
splot.lstyle = {'-', '--', ':', '-.'};
splot.lwidth = [0.5:0.25:1.5];
%
% *** initialize -- extract ensemble info and populate axes ************* %
%
% NOTE: dimension length is equal to number of variables minus one
%       (becasue the first is the parameter name)
if exist(s_in.str_ensname,'file')
    loc_params = fileread(s_in.str_ensname);
    loc_params = regexp(loc_params, '\n', 'split');
    n_dim      = length(loc_params);
    for n=[1:n_dim]
        loc_str = char(loc_params(n));
        if (~isempty(loc_str))
            loc_c = textscan(loc_str,'%s');
            loc_c = loc_c{1};
            n_var = length(loc_c);
            if (n == 1)
                if (isempty(splot.xlabel)) splot.xlabel = char(loc_c{1}); end
                splot.xticks = char(loc_c{2:n_var});
                xmax = n_var - 1;
            end
            if (n == 2)
                if (isempty(splot.ylabel)) splot.ylabel = char(loc_c{1}); end
                splot.yticks = char(loc_c{2:n_var});
                ymax = n_var - 1;
            end
            if (n == 3)
                if (isempty(splot.zlabel)) splot.zlabel = char(loc_c{1}); end
                splot.zticks = char(loc_c{2:n_var});
                zmax = n_var - 1;
            end
        end
    end
else
    disp([' ** ERROR: Cannot find the ensemble definition file: ' s_in.str_ensname]);
    disp(['           (It is created by fun_make_ensemble and may be in the directory you created the ensemble in.)']);
    disp([' ']);
    return;
end
%
% --- STEP #1 ----------------------------------------------------------- %
% define time-series variables to extract and plot
% -- see help for examples
% NOTE: remember that m must be incremented by 1 for each added variable
% \/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\
% /\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/
%
% set number of time-series data
n_par_ts = m;
%
% --- STEP #2 ----------------------------------------------------------- %
% define netCDF variables to extract and plot/analyse
% -- see help for examples
% NOTE: remember that m must be incremented by 1 for each added variable
% \/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\
% /\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/
%
% *** initialize -- process user options ******************************** %
%
% double-check variables have been requested!
if (~exist('data'))
    % ERROR
    disp([' ** ERROR: Define some variable to extract!']);
    disp([' ']);
    return;
end
% set total number of data
n_par = m;
% double-check (defined) number of requested variables
if (n_par ~= length(data))
    % ERROR
    disp([' ** ERROR: Inconsistency in the number of defined variables to process']);
    disp([' ']);
    return;
end
% set year to extract
loc_years   = num2cell(repmat(s_in.year,1,n_par));
[data.year] = loc_years{:};
%
% *** set up results arrays ********************************************* %
%
% create an array of zeros associated with each parameter
for n=1:n_par
    data(n).array = zeros(zmax,ymax,xmax);
end
%
% *** create figures for time-series ************************************ %
%
if (s_in.plotts)
    for n=1:n_par_ts
        % record figure ID
        data(n).hts = figure;
        % set up figure
        pbaspect([2 1 1]);
        xlabel('time (yr)');
        ylabel(data(n).dataunit);
        title(data(n).title);
        data(n).legend = {};
    end
end
%
% *** create figures for spectral power ********************************* %
%
if (s_in.plotsp)
    for n=1:n_par_ts
        % record figure ID
        data(n).hsp = figure;
        % set up figure
        pbaspect([2 1 1]);
        xlabel('frequency (kyr-1)');
        ylabel('spectral power');
        title(data(n).title);
        data(n).legend = {};
    end
end
%
% *********************************************************************** %

% *********************************************************************** %
% *** EXTRACT RESULTS AND PROCESS ENSEMBLE ****************************** %
% *********************************************************************** %
%
% loop through each (x,y,z) ensemble pair
% NOTE: ensemble member numbers now count up from ONE!
%       (and are in base16 ...)
% NOTE: (x,y,z) == (m,n,o)
xyz = 0;
% >>>>
for z=1:zmax
    % >>>>
    for y=1:ymax
        % >>>>
        for x=1:xmax
            %
            % ensemble member counter
            xyz = xyz + 1;
            %
            % *** initialize ts plotting ******************************** %
            %
            if (s_in.plotts)
                % set unique line style
                loc_lcolor = [1.0-z/zmax 1.0-y/ymax 1.0-x/xmax];
                loc_lstyle = splot.lstyle(randi(length(splot.lstyle)));
                loc_lwidth = splot.lwidth(randi(length(splot.lwidth)));
                loc_xyzstr = [hex2str(z) hex2str(y) hex2str(x)];
            end
            %
            % *** prepare results directory ***************************** %
            %
            % re-create experiment name
            loc_str_exp = [s_in.str_ensname '.' hex2str(z) hex2str(y) hex2str(x)];
            disp([' >> exp == ' loc_str_exp]);
            % test for occurrence of tar.gz extension
            if exist([s_in.str_expdir '/' loc_str_exp],'dir')
                loc_flag_unpack      = false;
                loc_flag_exptmissing = false;
            elseif exist([s_in.str_expdir '/' [loc_str_exp s_in.str_archext]],'file')
                disp(['    UN-PACKING ...']);
                untar([s_in.str_expdir '/' [loc_str_exp s_in.str_archext]],s_in.str_expdir);
                loc_flag_unpack      = true;
                loc_flag_exptmissing = false;
            else
                % ERROR (report as 'warning' and keep going)
                disp([' ** WARNING: Cannot find either results directory or archive file of experiment: ' loc_str_exp]);
                disp([' ']);
                loc_flag_unpack      = false;
                loc_flag_exptmissing = true;
            end
            %
            % *** extract specific variables **************************** %
            %
            % NOTE: the specified (time-slice) year is looked for
            %       and incomplete/crashed/missing runs are assigned NaN
            % NOTE: loc_flag_exptmissing does not have to be used explicitly
            %       (becasue missing files and time-slices are tested for)
            for n=1:n_par_ts
                % set filename
                loc_str_file = [s_in.str_tsroot '_' data(n).dataname s_in.str_tsext];
                % test for file
                if exist([s_in.str_expdir '/' loc_str_exp '/' s_in.str_resdir '/' loc_str_file],'file')
                    % read data
                    loc_array = load([s_in.str_expdir '/' loc_str_exp '/' s_in.str_resdir '/' loc_str_file],'ascii');
                    loc_data_i = find(loc_array(:,1) == data(n).year);
                    if ~isempty(loc_data_i)
                        loc_data = loc_array(loc_data_i,data(n).datacol);
                        % test for data difference request
                        if (isfield(data,'datacolD'))
                            if (~isempty(data(n).datacolD))
                                loc_data = loc_data - loc_array(loc_data_i,data(n).datacolD);
                            end
                        end
                        % write data
                        data(n).array(z,y,x) = data(n).scale*loc_data;
                    else
                        data(n).array(z,y,x) = NaN;
                        disp([' ** WARNING: Cannot find time-point: ' num2str(data(n).year)]);
                    end
                else
                    data(n).array(z,y,x) = NaN;
                    disp([' ** WARNING: Cannot find file: ' [s_in.str_expdir '/' loc_str_exp '/' s_in.str_resdir '/' loc_str_file]]);
                end
                %
                % *** add ensemble member ts to plot ******************** %
                %
                if (~isempty(loc_array) && s_in.plotts)
                    % switch to respective plot
                    figure(data(n).h);
                    hold on;
                    % add line!
                    % NOTE: the range of line styles are held in splot.lstyle 
                    %       the range of line thicknesses are held in splot.lrange
                    p = plot(loc_array(:,1),data(n).scale*loc_array(:,data(n).datacol));
                    p.Color = loc_lcolor;
                    p.LineStyle = loc_lstyle;
                    p.LineWidth = loc_lwidth;
                    hold off;
                    % create (z,y,z) ID (/legend label)
                    data(n).legend(xyz) = {loc_xyzstr};
                end
                %
                % *** add ensemble member sp to plot ******************** %
                %
                if (~isempty(loc_array) && s_in.plotsp)
                    % truncate time-series
                    i = find(loc_array(:,1)/1000.0 > s_in.mints_kyr);
                    loc_array = loc_array(i(1):end,:);
                    % remove mean from data
                    loc_array(:,data(n).datacol) = loc_array(:,data(n).datacol) - mean(loc_array(:,data(n).datacol));
                    %
                    loc_L = length(loc_array(:,1));
                    loc_p = ceil(log2(loc_L));
                    loc_nfft = 2^(loc_p+4);
                    loc_fs = 1.0 / ((loc_array(end,1) - loc_array(1,1))/(loc_L-1)/1000.0);
                    %
                    loc_y = fft(loc_array(:,data(n).datacol),loc_nfft);
                    loc_p2 = abs(loc_y).^2;
                    %
                    loc_p1 = loc_p2(1:loc_nfft/2 + 1);
                    loc_p1(2:end-1) = 2 * loc_p1(2:end-1);
                    %
                    loc_f = loc_fs * (0:(loc_nfft/2)) / loc_nfft;
                    % normalize power
                    if (~isnan(s_in.maxx_perkyr))
                        i = find(loc_f < s_in.maxx_perkyr);
                        loc_p = loc_p1 / mean(loc_p1(1:i(end)));
                    else
                        loc_p = loc_p1;
                    end
                    % switch to respective plot
                    figure(data(n).hsp);
                    hold on;
                    % add line!
                    p = plot(loc_f,loc_p);
                    p.Color     = loc_lcolor;
                    p.LineStyle = loc_lstyle;
                    p.LineWidth = loc_lwidth;
                    hold off;
                end
                %
            end
            %
            % *** process 3D netCDF ************************************* %
            %
            if (n_par > n_par_ts)
                n = n_par_ts;
                if loc_flag_exptmissing
                    % missing experiments => set all NaNs for results
                    for n=n_par_ts+1:n_par
                        data(n).array(z,y,x) = NaN;
                    end
                else
                    % --- STEP #4b -------------------------------------- %
                    % extract and plot/analyse netCDF variables
                    % \/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\
                    % /\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/
                    if (n ~= n_par)
                        % ERROR (fatal)
                        disp([' ** ERROR: Inconsistency in the number of processed variables']);
                        disp([' ']);
                        return;
                    end
                end
            end
            %
            % *** clean up ********************************************** %
            %
            % remote unpacked dir
            if loc_flag_unpack
                disp(['    REMOVE DIR']);
                rmdir([s_in.str_expdir '/' loc_str_exp],'s');
            end
            %
            % *********************************************************** %
            %
        end
        % <<<<
    end
    % <<<<
end
% <<<<
%
% *** save time-series plots ******************************************** %
%
if (s_in.plotts)
    for n=1:n_par_ts
        % switch to respective plot
        figure(data(n).h);
        % set axes
        axis([0.0 ceil(data(n).year) data(n).minmax]);
        % add legend
        legend(data(n).legend);
        % construct filename and create plot
        splot.filename   = [sin.str_outname  '.' data(n).dataname '.' num2str(data(n).datacol) '.ts'];
        % save!
        switch sin.format
            case {'pdf'}
                exportgraphics(gcf,[splot.filename '.' str_date '.pdf'],'BackgroundColor','none','ContentType','vector');
            case {'png','jpg','tif'}
                exportgraphics(gcf,[splot.filename '.' str_date '.' sin.format],'ContentType','image');
            otherwise
                % NO SAVED PLOT!
        end
    end
end
%
% *** save spectral power plots ***************************************** %
%
if (s_in.plotts)
    for n=1:n_par_ts
        % switch to respective plot
        figure(data(n).hsp);
        % set axes
        if (~isnan(s_in.maxx_perkyr)), xlim([0.0 s_in.maxx_perkyr]); end
        if (~isnan(s_in.maxy_power)),  ylim([0.0 s_in.maxy_power]); end
        % add legend
        legend(data(n).legend);
        % construct filename and create plot
        splot.filename   = [sin.str_outname  '.' data(n).dataname '.' num2str(data(n).datacol) '.ps'];
        % save!
        switch sin.format
            case {'pdf'}
                exportgraphics(gcf,[splot.filename '.' str_date '.pdf'],'BackgroundColor','none','ContentType','vector');
            case {'png','jpg','tif'}
                exportgraphics(gcf,[splot.filename '.' str_date '.' sin.format],'ContentType','image');
            otherwise
                % NO SAVED PLOT!
        end
    end
end
%
% *********************************************************************** %

% *********************************************************************** %
% *** PLOT 2D SLICES OF ENSEMBLE DATA *********************************** %
% *********************************************************************** %
%
for z=1:zmax
    % create gridded plots of ensemble
    % NOTE: PRESCRIBED SCALE
    % NTOE: use squeeze to turn 1xYxX -> YxX
    for n=1:n_par
        % test for data difference request (and modify filename)
        if (isfield(data,'datacolD'))
            if (~isempty(data(n).datacolD))
                data(n).dataname = ['D' data(n).dataname];
            end
        end
        % construct filename and create plot
        splot.filename   = [s_in.str_outname  '.' data(n).dataname '.' num2str(data(n).datacol) '.z_' hex2str(z)];
        splot.unitslabel = data(n).dataunit;
        splot.title      = data(n).title;
        % extract a usable 2D array
        loc_data = squeeze(data(n).array(z,:,:));
        if (ymax == 1)
            loc_data = loc_data';
        end
        plot_grid_2d(loc_data,data(n).minmax,'',splot);
        % save data
        % NOTE: y-axis is opposite to as displayed in the plot
        %      (counting rows down)
        fprint_2DM(loc_data,[],[splot.filename '.dat'],'%10.4f','%10.4f',true,false);
    end
end
%
% *********************************************************************** %

% *********************************************************************** %
% *** ANALYSE BEST(S) *************************************************** %
% *********************************************************************** %
%
for n=1:length(n_BESTS)
    %
    n_BEST = n_BESTS(n);
    %
    % *** find best ensemble member ************************************* %
    %
    mss_BEST = max(data(n_BEST).array,[],'all'); % best model skill score
    I = find(data(n_BEST).array == mss_BEST);
    [loc_z,loc_y,loc_x] = ind2sub([zmax ymax xmax],I);
    %
    % *** print best stats ********************************************** %
    %
    fid = fopen([s_in.str_outname '.' data(n_BEST).dataname '.' hex2str(loc_z) hex2str(loc_y) hex2str(loc_x) '.STATS.txt'], 'wt');
    fprintf(fid, '\n');
    fprintf(fid, '=== MSS STATS SUMMARY === \n');
    fprintf(fid, '\n');
    fprintf(fid, ['Best ensemble member (z,y,x) : ' hex2str(loc_z) hex2str(loc_y) hex2str(loc_x) '\n']); 
    fprintf(fid, ' >  x: %s %s \n', char(splot.xlabel),char(splot.xticks(loc_x,:)));
    fprintf(fid, ' >  y: %s %s \n', char(splot.ylabel),char(splot.yticks(loc_y,:)));
    fprintf(fid, ' >  z: %s %s \n', char(splot.zlabel),char(splot.zticks(loc_z,:)));    
    fprintf(fid, '\n');
    fprintf(fid, '------------------------- \n');
    fprintf(fid, 'Best individual M-scaores: \n');
    for n=1:n_par
        fprintf(fid, [data(n).dataname ' = %8.4f \n'], data(n).array(loc_z,loc_y,loc_x));
    end
    if (n_par > 1)
        fprintf(fid, '------------------------- \n');
        fprintf(fid, 'Overall best: \n');
        fprintf(fid, [data(n_BEST).dataname ' = %8.4f \n'], data(n_BEST).array(loc_z,loc_y,loc_x));
    end
    fprintf(fid, '------------------------- \n');
    fprintf(fid, '\n');
    fprintf(fid, '========================= \n');
    fprintf(fid, '\n');
    fclose(fid);
    %
    % *** prepare results directory ************************************* %
    %
    % NOTE: we already know that the 'best' experiment must exist!
    % re-create experiment name
    loc_str_exp = [s_in.str_ensname '.' hex2str(loc_z) hex2str(loc_y) hex2str(loc_x)];
    % test for occurrence of tar.gz extension
    if exist([s_in.str_expdir '/' loc_str_exp],'dir')
        loc_flag_unpack = false;
    else
        disp(['    UN-PACKING ...']);
        untar([s_in.str_expdir '/' [loc_str_exp s_in.str_archext]],s_in.str_expdir);
        loc_flag_unpack = true;
    end
    % create output filename
    loc_str_name = [s_in.str_outname '.' data(n_BEST).dataname '.' hex2str(loc_z) hex2str(loc_y) hex2str(loc_x) '.BEST'];
    %
    % *** analyse ******************************************************* %
    %
    % \/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\
    % /\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\\/\/\/\/\/\/\
    %
    % *** clean up ****************************************************** %
    %
    % remove unpacked dir
    if loc_flag_unpack
        disp(['    REMOVE DIR']);
         rmdir([s_in.str_expdir '/' loc_str_exp],'s');
    end
    %
    % ******************************************************************* %
    %
end
%
% *********************************************************************** %

% *********************************************************************** %
% *** END *************************************************************** %
% *********************************************************************** %
%
%
close all;
%
% *********************************************************************** %
