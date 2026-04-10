function Lidar_Camara_x2()
    clc
    clear
    disp('Program started');

    sim = remApi('remoteApi');
    sim.simxFinish(-1); % cerrar conexiones previas
    clientID = sim.simxStart('127.0.0.1',19999,true,true,5000,5);
    
    if (clientID > -1)
        disp('Connected to remote API server');
        
        
        baseFolder = 'S_nuevas3';
        lidarFolder = fullfile(baseFolder, 'Datos_Lidar_1'); % Cambiado a Lidar_1
        lidarFolder_2 = fullfile(baseFolder, 'Datos_Lidar_2'); %% --- LIDAR 2 --- Nueva carp    eta
        imgFolder = fullfile(baseFolder, 'Imagenes');
        
        if ~exist(lidarFolder,'dir')
            mkdir(lidarFolder);
        end 
        if ~exist(lidarFolder_2,'dir') %% --- LIDAR 2 ---
            mkdir(lidarFolder_2); %% --- LIDAR 2 ---
        end
        if ~exist(imgFolder,'dir')
            mkdir(imgFolder);
        end
        
        %% --- INICIALIZACIÓN DEL LIDAR 1 ---
        sim.simxGetStringSignal(clientID,'hokDistSignal',sim.simx_opmode_streaming);
        
        %% --- INICIALIZACIÓN DEL LIDAR 2 --- %% --- LIDAR 2 ---
        sim.simxGetStringSignal(clientID,'hokDistSignal_2',sim.simx_opmode_streaming); %% --- LIDAR 2 ---
        
        %% --- INICIALIZACIÓN DE LA CÁMARA ---
        [ret, Vs] = sim.simxGetObjectHandle(clientID,'/Vision_sensor',sim.simx_opmode_blocking);
        [resvs,reso,im] =sim.simxGetVisionSensorImage2(clientID, Vs, 0, sim.simx_opmode_streaming);
        pause(1); 
       
        %% --- BUCLE PRINCIPAL (Hasta que la simulación termine) ---
        lidarDataAll = {}; % celda para guardar lecturas del LiDAR 1
        lidarDataAll_2 = {}; %% --- LIDAR 2 --- Celda para el LiDAR 2
        k_img = 0;
        
        % Obtener el primer tiempo de ping para establecer una base
        [~, pingTime] = sim.simxGetPingTime(clientID);
        disp(['Ping time: ', num2str(pingTime), 'ms']);
        
        while sim.simxGetConnectionId(clientID) ~= -1 % La simulación se detiene cuando paramos la simulacion
            % --- Leer LIDAR 1 ---
            [res, rawData] = sim.simxGetStringSignal(clientID,'hokDistSignal',sim.simx_opmode_buffer);
            if res == sim.simx_return_ok && ~isempty(rawData)
                distances = sim.simxUnpackFloats(rawData);
                timestamp = sim.simxGetPingTime(clientID); % Usar el tiempo de ping como marca de tiempo
                lidarDataAll{end+1} = [timestamp, distances]; %#ok<AGROW>
            end
            
            % --- Leer LIDAR 2 --- %% --- LIDAR 2 ---
            [res_2, rawData_2] = sim.simxGetStringSignal(clientID,'hokDistSignal_2',sim.simx_opmode_buffer); 
            if res_2 == sim.simx_return_ok && ~isempty(rawData_2) 
                distances_2 = sim.simxUnpackFloats(rawData_2); 
                timestamp_2 = sim.simxGetPingTime(clientID);  
                lidarDataAll_2{end+1} = [timestamp_2, distances_2]; 
            end 
            
            % --- Leer IMAGEN ---
            [resvs,reso,im] = sim.simxGetVisionSensorImage2(clientID, Vs, 0, sim.simx_opmode_buffer);
             resvs
             
             res_2
            if resvs == sim.simx_return_ok
                figure(1); imshow(im);
                nombre = sprintf('%s/S_%d.jpg', imgFolder, k_img);
                imwrite(im, nombre, 'jpg');
                k_img = k_img + 1;
            end
            
             %pause(0.1);ajustar frecuencia de muestreo
        end
        
        %% --- GUARDAR DATOS LIDAR 1 EN CSV ---
        if ~isempty(lidarDataAll)
            % Convertir a matriz: cada fila = [tiempo, lecturas...]
            maxLen = max(cellfun(@numel, lidarDataAll));
            dataMat = nan(numel(lidarDataAll), maxLen);
            for i = 1:numel(lidarDataAll)
                row = lidarDataAll{i};
                dataMat(i,1:numel(row)) = row;
            end
            % Guardar CSV
            csvFile = fullfile(lidarFolder,'LidarData_1.csv'); % Nombre de archivo actualizado
            writematrix(dataMat, csvFile);
            disp(['Datos Lidar 1 guardados en: ' csvFile]);
        end
        
        %% --- GUARDAR DATOS LIDAR 2 EN CSV --- %% --- LIDAR 2 ---
        if ~isempty(lidarDataAll_2) %% --- LIDAR 2 ---
            % Convertir a matriz: cada fila = [tiempo, lecturas...]
            maxLen_2 = max(cellfun(@numel, lidarDataAll_2)); 
            dataMat_2 = nan(numel(lidarDataAll_2), maxLen_2); 
            for i = 1:numel(lidarDataAll_2)
                row_2 = lidarDataAll_2{i}; 
                dataMat_2(i,1:numel(row_2)) = row_2; 
            end
            % Guardar CSV
            csvFile_2 = fullfile(lidarFolder_2,'LidarData_2.csv'); 
            writematrix(dataMat_2, csvFile_2);
            disp(['Datos Lidar 2 guardados en: ' csvFile_2]); 
        end 
        
        pause(0.1) % ajusta frecuncia de muestreo
        %% Cierre de conexión
        sim.simxGetPingTime(clientID);
        sim.simxFinish(clientID);
    else
        disp('Failed connecting to remote API server');
    end
    
    sim.delete(); 
    disp('Program ended');
end