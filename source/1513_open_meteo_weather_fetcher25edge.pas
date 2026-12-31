// maXbox5 / maXbox6 Script: Open-Meteo API Real-Time Weather Fetcher & Parser
// Connects to Open-Meteo REST API (https://api.open-meteo.com/v1/forecast), メテオマックス
// retrieves live WMO weather metrics (Temperature, Wind Speed, Weathercode), for Tutor 210
// parses JSON response parameters as RestClient, and renders a GUI Meteo Overview.  🌧️❄️🌤️ 📅

program Open_Meteo_Weather_Fetcher25Edge;

const TESTURL='https://api.open-meteo.com/v1/forecast?latitude=46.9480000000&longitude=7.4500000000&'+
              'current_weather=true&hourly=temperature_2m,relative_humidity_2m,wind_speed_10m';
              
      JSDirectHost = 'https://raw.githack.com/maxkleiner/meteobox/main/meteomax4.htm';
              

const TESTJSON=
         '{                           '+lf+
         '  "place_id": 2593452,      '+lf+
         '  "lat": "46.9480",         '+lf+
         '  "lon": "7.4500",          '+lf+
         '  "display_name": "Bern, Verwaltungskreis Bern-Mittelland, Espace Mittelland,Bern,Schweiz", '+lf+
         '  "address": {              '+lf+
         '    "city": "Bern",         '+lf+
         '    "county": "Verwaltungskreis Bern-Mittelland", '+lf+
         '    "state": "Bern",        '+lf+
         '    "country": "Schweiz",   '+lf+
         '    "country_code": "ch"    '+lf+
         '  }                         '+lf+
         '}                           ';
         
const CITYITEMS = 15;         

type
  TCityRecord = record
    Name: string;
    Country: string;
    Lat: Double;
    Lon: Double;
  end;

var
  Form1: TForm;
  CboCity: TComboBox;
  EditLat, EditLon: TEdit;
  BtnFetch, BtnClear, BtnSave: TButton;
  MemoLog: TMemo;
  LblTitle, LblStatus, LblTemp, LblWind, LblCondition: TLabel;
  
  Cits: array[0..CITYITEMS] of TCityRecord;

procedure InitCities;
begin
  Cits[0].Name:= 'Zurich'; Cits[0].Country:='Switzerland'; Cits[0].Lat:= 47.3769; Cits[0].Lon:= 8.5417;
  Cits[1].Name:= 'Berlin'; Cits[1].Country:='Germany';     Cits[1].Lat:= 52.5200; Cits[1].Lon:= 13.4050;
  Cits[2].Name:= 'London'; Cits[2].Country:='United Kingdom';Cits[2].Lat:= 51.5074;Cits[2].Lon:= -0.1278;
  Cits[3].Name:= 'Tokyo';  Cits[3].Country:='Japan';       Cits[3].Lat:= 35.6762; Cits[3].Lon:= 139.6503;
  Cits[4].Name:='New York';Cits[4].Country:='United States';Cits[4].Lat:= 40.7128;Cits[4].Lon:=-74.0060;
  Cits[5].Name:= 'Paris';  Cits[5].Country:='France';      Cits[5].Lat:= 48.8566; Cits[5].Lon:= 2.3522;
  Cits[6].Name:= 'Geneva'; Cits[6].Country:='Switzerland'; Cits[6].Lat:= 46.2044; Cits[6].Lon:= 6.1432;
  Cits[7].Name:= 'Rome';   Cits[7].Country:='Italy';       Cits[7].Lat:= 41.9028; Cits[7].Lon:= 12.4964;
  Cits[8].Name:= 'Bern';   Cits[8].Country:='Switzerland'; Cits[8].Lat:= 46.948; Cits[8].Lon:= 7.450;
  Cits[9].Name:= 'Kiruna'; Cits[9].Country:='Sweden'; Cits[9].Lat:= 67.8557; Cits[9].Lon:= 20.2251;
  Cits[10].Name:='Singapore';Cits[10].Country:='Singapore';Cits[10].Lat:=1.352;Cits[10].Lon:= 103.820;
  Cits[11].Name:='Sydney';Cits[11].Country:='Australia';Cits[11].Lat:=-33.869;Cits[11].Lon:= 151.209;
  Cits[12].Name:='São Paulo';Cits[12].Country:='Brazil';Cits[12].Lat:=-23.550;Cits[12].Lon:= -46.633;
  Cits[13].Name:='Peking/Beijing';Cits[13].Country:='China';Cits[13].Lat:=39.9042;Cits[13].Lon:= 116.4074;
  Cits[14].Name:='Mumbai';Cits[14].Country:='India';Cits[14].Lat:=19.0760;Cits[14].Lon:= 72.8777;
  Cits[15].Name:='Aconcagua';Cits[15].Country:='Argentina';Cits[15].Lat:=-32.6531;Cits[15].Lon:= -70.0120;

 //5.7386511964801095, 104.25798041094032
end;

// Convert WMO Weather Code to human-readable description
function DecodeWMOCode(Code: Integer): string;
begin
  case Code of
    0: Result:= 'Clear Sky (☀️)';
    1: Result:= 'Mainly Clear (🌤️)';
    2: Result:= 'Partly Cloudy (⛅)';
    3: Result:= 'Overcast (☁️)';
    45, 48: Result:= 'Fog / Depositing Rime Fog (🌫️)';
    51, 53, 55: Result:= 'Drizzle: Light/Moderate/Dense (🌧️)';
    56, 57: Result:= 'Freezing Drizzle (🌧️❄️)';
    61: Result:= 'Slight Rain (🌦️)';
    63: Result:= 'Moderate Rain (🌧️)';
    65: Result:= 'Heavy Rain (🌧️🌧️)';
    66, 67: Result:= 'Freezing Rain (🌧️❄️)';
    71: Result:= 'Slight Snow Fall (🌨️)';
    73: Result:= 'Moderate Snow Fall (❄️)';
    75: Result:= 'Heavy Snow Fall (❄️❄️)';
    77: Result:= 'Snow Grains (❄️)';
    80, 81, 82: Result:= 'Rain Showers: Slight/Moderate/Violent (🌦️)';
    85, 86: Result:= 'Snow Showers (🌨️)';
    95: Result:= 'Thunderstorm (🌩️)';
    96, 99: Result:= 'Thunderstorm with Hail (🌩️🧊)';
  else
    Result:= 'Variable Meteo Conditions (Code: ' + IntToStr(Code) + ')';
  end;
end;

function DecodeWMOCodeUtf16(Code: Integer): string;
begin
  case Code of
    0:          Result := 'Clear Sky ' #$2600#$FE0F;                                   // ☀️
    1:          Result:= 'Mainly Clear ' #$D83C#$DF24#$FE0F;                           // 🌤️
    2:          Result:= 'Partly Cloudy ' #$26C5;                                      // ⛅
    3:          Result:= 'Overcast ' #$2601#$FE0F;                                     // ☁️
    45, 48:     Result:= 'Fog / Depositing Rime Fog ' #$D83C#$DF2B#$FE0F;              // 🌫️
    51, 53, 55: Result:= 'Drizzle: Light/Moderate/Dense ' #$D83C#$DF27#$FE0F;          // 🌧️
    56, 57:     Result:= 'Freezing Drizzle ' #$D83C#$DF27#$FE0F#$2744#$FE0F;           // 🌧️❄️
    61:         Result:= 'Slight Rain ' #$D83C#$DF26#$FE0F;                            // 🌦️
    63:         Result:= 'Moderate Rain ' #$D83C#$DF27#$FE0F;                          // 🌧️
    65:         Result:= 'Heavy Rain ' #$D83C#$DF27#$FE0F#$D83C#$DF27#$FE0F;           // 🌧️🌧️
    66, 67:     Result:= 'Freezing Rain ' #$D83C#$DF27#$FE0F#$2744#$FE0F;              // 🌧️❄️
    71:         Result:= 'Slight Snow Fall ' #$D83C#$DF28#$FE0F;                       // 🌨️
    73, 77:     Result:= 'Moderate Snow Fall / Grains ' #$2744#$FE0F;                  // ❄️
    75:         Result:= 'Heavy Snow Fall ' #$2744#$FE0F#$2744#$FE0F;                  // ❄️❄️
    80:         Result:= 'Slight Rain Showers ' #$D83C#$DF26#$FE0F;                    // 🌦️
    81:         Result:= 'Moderate Rain Showers ' #$D83C#$DF27#$FE0F;                  // 🌧️
    82:         Result:= 'Violent Rain Showers ' #$D83C#$DF27#$FE0F#$D83C#$DF27#$FE0F; // 🌧️🌧️
    85:         Result:= 'Slight Snow Showers ' #$D83C#$DF28#$FE0F;                    // 🌨️
    86:         Result:= 'Heavy Snow Showers ' #$2744#$FE0F#$2744#$FE0F;               // ❄️❄️
    95:         Result:= 'Thunderstorm ' #$D83C#$DF29#$FE0F;                           // 🌩️
    96, 99:     Result:= 'Thunderstorm with Hail ' #$D83C#$DF29#$FE0F#$D83E#$DDCA;     // 🌩️🧊
  else
    Result:= 'Variable Meteo Conditions (Code: ' + IntToStr(Code) + ')';
  end;
end;

// Helper to extract text string from JSON string key
function ExtractJsonString(const Json, Key: string): string;
var
  KeyPos, StartPos, EndPos: Integer;
begin
  Result:= 'N/A';
  KeyPos:= Pos('"' + Key + '":', Json);
  if KeyPos > 0 then begin
    StartPos:= KeyPos + Length('"' + Key + '":');
    while (StartPos <= Length(Json)) and (Json[StartPos] in [' ', ':', '"']) do
      Inc(StartPos);
    EndPos:= StartPos;
    while (EndPos <= Length(Json)) and (Json[EndPos] <> '"') do
      Inc(EndPos);

    Result:= Copy(Json, StartPos, EndPos - StartPos);
  end;
end;


function TRestClient6_AskWeather(apiurl: string;
              var TempStr, WindStr, CodeStr, TimeStr, ElevStr: string):string;
begin
  with TRestClient.create(self) do begin
    ConnectionType:= hctWinInet;
    //OnResponse:= @TRestOnResponseEvent2;
    try
      with TMcJsonItem.Create() do begin 
       // asJson:=(Resource('https://api.openweathermap.org/data/2.5/weather?q='+
         //                     loc+'&units=metric&appid='+OWMKEY).get()); 
         asJson:=(Resource(apiurl).get()); 
         elevstr:= values['elevation'].asstring    
         TempStr:= values['current_weather']['temperature'].asstring;  
         WindStr:= values['current_weather']['windspeed'].asstring;  
         codeStr:= values['current_weather']['weathercode'].asstring;   
         Timestr:= values['current_weather']['time'].asstring;        
        //writeln(formatjson(tostring1));
        result:= 'got the meteoparams back:'+DateTimeToINetDateTimeStr( now);
        free;
      end;
    finally
      Free;
    except  
      writeln('AOM_Except:'+ExceptiontoString(exceptiontype,exceptionparam));
    end; 
  end; //with   
end; 

// HTTP GET Request using WinInet / HttpGET in maXbox
function FetchOpenMeteoJson(Lat, Lon: Double): string;
var
  ApiUrl, LatStr, LonStr: string;
  var Httpreq: THttpRequestC;
begin
  LatStr:= FloatToStr(Lat);
  LonStr:= FloatToStr(Lon);
  // Open-Meteo REST Endpoint
  ApiUrl:= 'https://api.open-meteo.com/v1/forecast?latitude=' + LatStr + 
            '&longitude=' + LonStr + 
            '&current_weather=true&hourly=temperature_2m,relative_humidity_2m,surface_pressure,wind_speed_10m';
            
  MemoLog.Lines.Add('Connecting to Open-Meteo REST API...');
  MemoLog.Lines.Add('URL: ' + ApiUrl);
  writ('debug URL: ' + ApiUrl); 
  
  httpreq:= THttpRequestC.create(self);
  try
    //In maXbox environment, GetHTTP / GetURLAsString / HttpGet fetches web contents
    httpreq.headers.add('Accept: application/json; charset=utf-8');
     if httpreq.get(ApiUrl) then
       result:= (httpreq.Response.ContentAsString);
  finally
    writeln('Status3_httpreq.: '+gethttpcod(httpreq.Response.statuscode2))
    httpreq.Free;   
  except
    Result:= '{"error": true, "reason": "HTTP Connection Failed"}';
  end;
end;

function GetLocationNameFromCoords(Lat, Lon: Double): string;
var ApiUrl, JsonResponse, LocationName: string;
begin
  // Construct Reverse Geocoding REST URL
  ApiUrl:= 'https://nominatim.openstreetmap.org/reverse?format=json&lat=' + 
                                   FloatToStr(Lat) + '&lon=' + FloatToStr(Lon);
  try
    // Send HTTP GET request as string
    JsonResponse:= utf8toAnsi(httpGetDirect2(ApiUrl));
    //writ(formatjson(jsonresponse));
    // Extract 'display_name' string key from JSON
    LocationName:= ExtractJsonString(JsonResponse, 'display_name');
    Result:= LocationName;
  except
    Result:= 'Location lookup failed'+ExceptiontoString(exceptiontype,exceptionparam);
  end;
end;

procedure OnCityChange(Sender: TObject);
var Idx: Integer;
begin
  Idx:= CboCity.ItemIndex;
  if (Idx >= 0) and (Idx <= CITYITEMS) then begin
    EditLat.Text:= FloatToStr(Cits[Idx].Lat);
    EditLon.Text:= FloatToStr(Cits[Idx].Lon);
  end;
end;

procedure ExecuteFetchWeather(Sender: TObject);
var
  LatVal, LonVal: Double;
  JsonResponse, JsonResponse2: string;
  TempStr, WindStr, winddir,pressure,CodeStr,TimeStr,ElevStr,CityName, latlonstr: string;
  WmoCode, apos: Integer;
begin
  CityName:= CboCity.Text;
  try
    LatVal:= StrToFloat(EditLat.Text);
    LonVal:= StrToFloat(EditLon.Text);
  except
    ShowMessage('Please enter valid numeric Latitude and Longitude values.');
    Exit;
  end;

  MemoLog.Clear;
  MemoLog.Lines.Add('=======================================================================');
  MemoLog.Lines.Add('                   OPEN-METEO REST API WEATHER REPORT');
  MemoLog.Lines.Add('=======================================================================');
  MemoLog.Lines.Add('Target City: '+ CityName+' (Lat: '+FloatToStr(LatVal)+', Lon: '+FloatToStr(LonVal)+')');
  MemoLog.Lines.Add('API Provider: Open-Meteo (https://open-meteo.com)');
  MemoLog.Lines.Add('-----------------------------------------------------------------------');
  memolog.lines.add(GetLocationNameFromCoords(LatVal, LonVal));
  // Perform API Fetch
  JsonResponse:= ' ';
  JsonResponse:= (FetchOpenMeteoJson(LatVal, LonVal));
  writ(jsonresponse)

  if Pos('error', JsonResponse) > 0 then begin
    MemoLog.Lines.Add('');
    MemoLog.Lines.Add('RAW JSON RESPONSE RECEIVED:');
    MemoLog.Lines.Add(JsonResponse);
    MemoLog.Lines.Add('');
    MemoLog.Lines.Add('Note: If running in an offline sandbox, API requests require internet connectivity.');
  end else begin
    MemoLog.Lines.Add('HTTP 200 OK — Data retrieved successfully.');
  end;
 
   // Extract Key Parameters
   //writ('test url:'+TRestClient6_AskWeather(TESTURL, TempStr,WindStr,CodeStr,TimeStr,ElevStr));
   with TMcJsonItem.Create() do begin 
       // asJson:=(Resource('https://api.openweathermap.org/data/2.5/weather?q='+
         //                     loc+'&units=metric&appid='+OWMKEY).get()); 
       asJson:=(jsonresponse); 
       elevstr:= values['elevation'].asstring   
       latlonstr:= values['latitude'].asstring;
       latlonstr:= latlonstr+' -- '+values['longitude'].asstring; 
       TempStr:= values['current_weather']['temperature'].asstring;  
       WindStr:= values['current_weather']['windspeed'].asstring;  
       Winddir:= values['current_weather']['winddirection'].asstring;  
       codeStr:= values['current_weather']['weathercode'].asstring;   
       Timestr:= values['current_weather']['time'].asstring;  //}  
       pressure:= values['hourly']['surface_pressure'].items[HourOfTheDay(now)+1].asstring;    
       //writeln(formatjson(jsonresponse));
       writ( 'got the meteoparams back: '+DateTimeToINetDateTimeStr( now));
       free;
    end;
   
 if CodeStr <> 'N/A' then
    WmoCode:= StrToIntDef(CodeStr, 0)
  else
    WmoCode:= 0;

  // Update Telemetry Labels
  LblTemp.Caption:= 'Temperature: '+ TempStr+ ' °C';
  LblWind.Caption:= 'Wind Speed: '+ WindStr+ ' km/h';
  LblCondition.Caption:= 'Condition: '+ DecodeWMOCodeUTF16(WmoCode);
  LblStatus.Caption:= 'Last Updated: '+ TimeStr+ ' | Elevation: '+ ElevStr + ' m';

  MemoLog.Lines.Add('-----------------------------------------------------------------------');
  MemoLog.Lines.Add('PARSED METEO METRICS:');
  MemoLog.Lines.Add('  • Time Stamp:   '+ TimeStr);
  MemoLog.Lines.Add('  • Temperature:  '+ TempStr + ' °C');
  MemoLog.Lines.Add('  • Wind Speed:   '+ WindStr + ' km/h');
  MemoLog.Lines.Add('  • Wind Dir:     '+ WindDir+ ' °');
  MemoLog.Lines.Add('  • Pressure:     '+ pressure+ ' hPa');
  MemoLog.Lines.Add('  • WMO Code:     '+ CodeStr + ' -> '+ DecodeWMOCodeUTF16(WmoCode));
  MemoLog.Lines.Add('  • Elevation:    '+ ElevStr + ' meters above sea level');
  memolog.lines.add('  • Lat-Long:     '+latlonstr);
  MemoLog.Lines.Add('-----------------------------------------------------------------------');
  MemoLog.Lines.Add('RAW JSON PAYLOAD:');
  MemoLog.Lines.Add((JsonResponse));
  MemoLog.Lines.Add('=======================================================================');
end;

procedure ClearLog(Sender: TObject);
begin
  MemoLog.Clear;
  MemoLog.Lines.Add('Ready. Select a city or enter coordinates and click "Fetch Weather Data".');
end;

procedure SaveReport(Sender: TObject);
begin
  MemoLog.Lines.SaveToFile('open_meteo_weather_report3.txt');
  ShowMessage('Weather report saved to open_meteo_weather_report.txt');
end;

function FetchWeatherByDate(Lat, Lon: Double; DateStr: string): string;
var ApiUrl: string;
begin
  // DateStr format: 'YYYY-MM-DD' (e.g., '2026-12-08')
  ApiUrl:= 'https://api.open-meteo.com/v1/forecast?latitude=' + FloatToStr(Lat) + 
            '&longitude=' + FloatToStr(Lon) + 
            '&start_date=' + DateStr + 
            '&end_date=' + DateStr + 
            '&hourly=temperature_2m,relative_humidity_2m,surface_pressure,weathercode';
  try
    Result:= httpGetDirect2(ApiUrl);
  except
    Result:= '{"error": true, "reason": "Connection failed"}';
  end;
end;

// Example Usage in maXbox:
procedure GetSpecificDateWeather;
var JsonResponse, SelectedDate: string;
begin
  SelectedDate:= '2026-12-08'; // Or format from TDateTimePicker
  JsonResponse:= FetchWeatherByDate(47.3769, 8.5417, SelectedDate);
  ShowMessage('API Response: ' + JsonResponse);
end;

procedure BuildMeteoForm;
var i: Integer;
begin
  InitCities;
  Application.Initialize;
  Form1:= TForm.Create(Application);
  Form1.Caption:= 'maXbox Weather Analytics: Open-Meteo REST API Client 25';
  Form1.SetBounds(100, 80, 990, 850);
  Form1.Position:= poScreenCenter;
  form1.Icon.LoadFromResourceName(HInstance,'XGMAPS');//'ZHISTOGRAM'); 
  Form1.Color:= RGB(15, 23, 42);

  LblTitle:= TLabel.Create(Form1); LblTitle.Parent:= Form1;
  LblTitle.SetBounds(20, 14, 840, 26);
  LblTitle.Caption:= 'Open-Meteo REST API: Live Weather & Meteorological Data Fetcher';
  LblTitle.Font.Name:= 'Arial'; LblTitle.Font.Size:= 11; LblTitle.Font.Style2:= fsBold2;
  LblTitle.Font.Color:= RGB(241, 245, 249);

  // City Selector Dropdown
  CboCity:= TComboBox.Create(Form1); CboCity.Parent:= Form1;
  CboCity.SetBounds(20, 48, 210, 28);
  for i:= 0 to CITYITEMS do
    CboCity.Items.Add(Cits[i].Name + ' (' + Cits[i].Country + ')');
  CboCity.ItemIndex:= 0;
  CboCity.OnChange:= @OnCityChange;

  EditLat:= TEdit.Create(Form1); EditLat.Parent:= Form1;
  EditLat.SetBounds(240, 48, 90, 28); EditLat.Text:= '47.3769';
  EditLon:= TEdit.Create(Form1); EditLon.Parent:= Form1;
  EditLon.SetBounds(340, 48, 90, 28); EditLon.Text:= '8.5417';

  BtnFetch:= TButton.Create(Form1); BtnFetch.Parent:= Form1;
  BtnFetch.SetBounds(480, 46, 160, 32);
  BtnFetch.Caption:= 'Fetch Weather Data';
  BtnFetch.OnClick:= @ExecuteFetchWeather;

  BtnClear:= TButton.Create(Form1); BtnClear.Parent:= Form1;
  BtnClear.SetBounds(650, 46, 110, 32);
  BtnClear.Caption:= '&Clear';
  BtnClear.OnClick:= @ClearLog;
  BtnSave:= TButton.Create(Form1); BtnSave.Parent:= Form1;
  BtnSave.SetBounds(770, 46, 140, 32);
  BtnSave.Caption:= 'Save Report';
  BtnSave.OnClick:= @SaveReport;

  // Key Metric Cards
  LblTemp:= TLabel.Create(Form1); LblTemp.Parent:= Form1;
  LblTemp.SetBounds(20, 92, 260, 22);
  LblTemp.Caption:= 'Temperature: -- °C';
  LblTemp.Font.Name:= 'Arial'; LblTemp.Font.Size:= 10; LblTemp.Font.Style2:= fsBold2;
  LblTemp.Font.Color:= RGB(56, 189, 248);

  LblWind:= TLabel.Create(Form1); LblWind.Parent:= Form1;
  LblWind.SetBounds(290, 92, 240, 22);
  LblWind.Caption:= 'Wind Speed: -- km/h';
  LblWind.Font.Name:= 'Arial'; LblWind.Font.Size:= 10; LblWind.Font.Style2:= fsBold2;
  LblWind.Font.Color:= RGB(74, 222, 128);
  LblCondition:= TLabel.Create(Form1); LblCondition.Parent:= Form1;
  LblCondition.SetBounds(540, 92, 300, 22);
  LblCondition.Caption:= 'Condition: Select city & click Fetch';
  LblCondition.Font.Name:= 'Arial'; LblCondition.Font.Size:= 10; LblCondition.Font.Style2:= fsBold2;
  LblCondition.Font.Color:= RGB(251, 146, 60);

  // Memo Log Display
  MemoLog:= TMemo.Create(Form1); MemoLog.Parent:= Form1;
  MemoLog.SetBounds(20, 126, 920, 615);
  MemoLog.Font.Name:= 'Courier New'; MemoLog.Font.Size:= 9;
  MemoLog.Color:= RGB(30, 41, 59); MemoLog.Font.Color:= RGB(226, 232, 240);
  MemoLog.ScrollBars:= ssBoth;

  LblStatus:= TLabel.Create(Form1); LblStatus.Parent:= Form1;
  LblStatus.SetBounds(20, 750, 820, 20);
  LblStatus.Caption:= 'Status: Ready | Open-Meteo REST API Client';
  LblStatus.Font.Color:= RGB(148, 163, 184);

  ClearLog(nil);
  ExecuteFetchWeather(self);
  Form1.ShowModal;
  Form1.Free;
end;

procedure letGeoJson_EdgeJS(zoom, lon,lat: double);
 begin
   with TEdgeViewForm.create(self) do begin
     width:= 1600;
     height:= 1000;
     caption:= caption+ ' - Open-Meteo Weather Station'
     //savestring(exepath+'geojsonpolygon.geojson', utf8encode(GEOJSON_Layer));       
     pagecontrol1.height:= 115;
     edit1.text:= JSDIRECTHost; //'https://wttr.in/Bern';
     //edit1.text:= Format(OSM_URLFormat,[zoom, lon,lat]); //'https://wttr.in/Bern';
     btngoclick(self);
     sleep(1500);
     //btnExecuteScriptClick(self);
     //memoHTML.Text:= HTML_JS_GEOJSONStr; //GEOJSON_Layer;  //HTML_JS_GEOJSONStr;
     //btnSetSourceClick(self);  //}
     showmodal
     free;
   end; 
 end;  


var CityName:string;

begin
   writeln(#$d83d#$de42); 
   writeln('metro:'#$5730#$4E0B#$9244);
   writ('Clear Sky ' #$2600#$FE0F);     
   writ('Partly Cloudy ' #$26c5);   
   maxform1.setconsole;
   BuildMeteoForm();
   //ExecuteFetchWeather(self);
  // writ(TRestClient6_AskWeather(TESTURL));
  // openWeb('https://raw.githack.com/maxkleiner/maXbox5/main/assets/weatherstation.htm')
  
  CityName:= GetLocationNameFromCoords(46.9480, 7.4500);
  Writ('Test Coordinates belong to: ' + CityName);
  letGeoJson_EdgeJS(8, 0,0);
  
  //writ(TRestClient6_AskWeather(TESTURL, TempStr,WindStr,CodeStr,TimeStr,ElevStr));
  //openWeb('https://raw.githack.com/maxkleiner/maXbox5/main/assets/meteomax4.htm')
  //openWeb('https://raw.githack.com/maxkleiner/meteobox/main/source/meteomax4.htm');
end.

Ref: https://teetrain2.wordpress.com/2026/12/08/weather-station/
     https://maxkleiner1.medium.com/weather-station-2-f83e6816e469
     view-source:https://raw.githack.com/maxkleiner/maXbox5/main/assets/weatherstation.htm
     maXbox Weather Station Reference Implementation 
     https://github.com/maxkleiner/meteobox

How the Script Works
Open-Meteo REST Endpoint Integration: Sends an HTTP GET request to the Open-Meteo REST API:
https://api.open-meteo.com/v1/forecast?latitude={LAT}&longitude={LON}&current_weather=true&hourly=temperature_2m,
relative_humidity_2m,wind_speed_10m
  option:  Result:= httpGetDirect2(ApiUrl);
   with TRestClient.create(self) do begin
     ConnectionType:= hctWinInet;
     result:=(Resource(apiurl).get()); 
    free; end;   //}
 
Pre-configured City Coordinates: Includes quick-select coordinates for major cities (Zurich, 
Geneva, Berlin, London, Paris, New York, Tokyo, Rome) 
as well as custom Latitude / Longitude input fields.
JSON Parameter Extraction: 
 Parses key meteorological parameters directly from the JSON payload:
 temperature: Current ambient temperature in °C.
 windspeed: Current wind speed in km/h.
 weathercode: WMO weather code.
 time: Forecast/measurement timestamp.
 elevation: Location altitude in meters above sea level.
WMO Weather Code Interpreter: 
 Maps WMO codes to human-readable weather descriptions (e.g., Code 0 = Clear Sky, Code 3 = Overcast, 
 Code 61 = Rain, Code 95 = Thunderstorm).
How to Run in maXbox
 Open open_meteo_weather_fetcher.pas from your Studio panel.
 Copy and paste the Object Pascal script into maXbox5 or maXbox6.
 Press F9 (or click Run) to open the GUI application form.
 Select a city or enter coordinates, then click Fetch Weather Data to request and display the meteo report!

In **maXbox** (and Object Pascal / Delphi), Unicode characters and emojis can be represented using 
**UTF-16 hex literals** (`#$XXXX`). 
Because basic symbols (like ☀️ or ⛅) reside in the Basic Multilingual Plane (BMP), they require 
a single 16-bit code unit (`#$2600`). 
Supplementary characters like weather emojis (🌤️, 🌧️, 🌩️) require **UTF-16 surrogate pairs** 
(High Surrogate `#$D83C` + Low Surrogate `#$DFXX`).
 ---
 
 Coordinates belong to: 48, Kramgasse, Altstadt, Grünes Quartier, Stadtteil I, Bern, Verwaltungskreis Bern-Mittelland, Verwaltungsregion Bern-Mittelland, Bern/Berne, 3011, Schweiz / Suisse / Svizzera / Svizra

### **WMO Weather Code UTF-16 Mapping Table**

| WMO Code | Weather Condition | Emoji | Pascal UTF-16 Hex Literal |
| :--- | :--- | :---: | :--- |
| **0** | Clear Sky | ☀️ | `#$2600#$FE0F` |
| **1** | Mainly Clear | 🌤️ | `#$D83C#$DF24#$FE0F` |
| **2** | Partly Cloudy | ⛅ | `#$26C5` |
| **3** | Overcast | ☁️ | `#$2601#$FE0F` |
| **45, 48** | Fog / Rime Fog | 🌫️ | `#$D83C#$DF2B#$FE0F` |
| **51, 53, 55** | Drizzle (Light/Moderate/Dense) | 🌧️ | `#$D83C#$DF27#$FE0F` |
| **56, 57** | Freezing Drizzle | 🌧️❄️ | `#$D83C#$DF27#$FE0F#$2744#$FE0F` |
| **61** | Slight Rain | 🌦️ | `#$D83C#$DF26#$FE0F` |
| **63** | Moderate Rain | 🌧️ | `#$D83C#$DF27#$FE0F` |
| **65** | Heavy Rain | 🌧️🌧️ | `#$D83C#$DF27#$FE0F#$D83C#$DF27#$FE0F` |
| **66, 67** | Freezing Rain | 🌧️❄️ | `#$D83C#$DF27#$FE0F#$2744#$FE0F` |
| **71** | Slight Snow Fall | 🌨️ | `#$D83C#$DF28#$FE0F` |
| **73, 77** | Moderate Snow / Grains | ❄️ | `#$2744#$FE0F` |
| **75** | Heavy Snow Fall | ❄️❄️ | `#$2744#$FE0F#$2744#$FE0F` |
| **80** | Slight Rain Showers | 🌦️ | `#$D83C#$DF26#$FE0F` |
| **81** | Moderate Rain Showers | 🌧️ | `#$D83C#$DF27#$FE0F` |
| **82** | Violent Rain Showers | 🌧️🌧️ | `#$D83C#$DF27#$FE0F#$D83C#$DF27#$FE0F` |
| **85** | Slight Snow Showers | 🌨️ | `#$D83C#$DF28#$FE0F` |
| **86** | Heavy Snow Showers | ❄️❄️ | `#$2744#$FE0F#$2744#$FE0F` |
| **95** | Thunderstorm | 🌩️ | `#$D83C#$DF29#$FE0F` |
| **96, 99** | Thunderstorm with Hail | 🌩️🧊 | `#$D83C#$DF29#$FE0F#$D83E#$DDCA` |

---

### **maXbox Pascal Function Implementation**

You can paste this function directly into your maXbox script to convert raw WMO integer codes into UTF-16 
weather string descriptions:

```pascal
function DecodeWMOCodeUtf16(Code: Integer): string;
begin
  case Code of
    0:          Result:= 'Clear Sky ' + #$2600#$FE0F;                                              // ☀️
    1:          Result:= 'Mainly Clear ' + #$D83C#$DF24#$FE0F;                                      // 🌤️
    2:          Result:= 'Partly Cloudy ' + #$26C5;                                                // ⛅
    3:          Result:= 'Overcast ' + #$2601#$FE0F;                                               // ☁️
    45, 48:     Result:= 'Fog / Depositing Rime Fog ' + #$D83C#$DF2B#$FE0F;                        // 🌫️
    51, 53, 55: Result:= 'Drizzle: Light/Moderate/Dense ' + #$D83C#$DF27#$FE0F;                   // 🌧️
    56, 57:     Result:= 'Freezing Drizzle ' + #$D83C#$DF27#$FE0F#$2744#$FE0F;                      // 🌧️❄️
    61:         Result:= 'Slight Rain ' + #$D83C#$DF26#$FE0F;                                      // 🌦️
    63:         Result:= 'Moderate Rain ' + #$D83C#$DF27#$FE0F;                                    // 🌧️
    65:         Result:= 'Heavy Rain ' + #$D83C#$DF27#$FE0F#$D83C#$DF27#$FE0F;                     // 🌧️🌧️
    66, 67:     Result:= 'Freezing Rain ' + #$D83C#$DF27#$FE0F#$2744#$FE0F;                        // 🌧️❄️
    71:         Result:= 'Slight Snow Fall ' + #$D83C#$DF28#$FE0F;                                 // 🌨️
    73, 77:     Result:= 'Moderate Snow Fall / Grains ' + #$2744#$FE0F;                            // ❄️
    75:         Result:= 'Heavy Snow Fall ' + #$2744#$FE0F#$2744#$FE0F;                            // ❄️❄️
    80:         Result:= 'Slight Rain Showers ' + #$D83C#$DF26#$FE0F;                              // 🌦️
    81:         Result:= 'Moderate Rain Showers ' + #$D83C#$DF27#$FE0F;                            // 🌧️
    82:         Result:= 'Violent Rain Showers ' + #$D83C#$DF27#$FE0F#$D83C#$DF27#$FE0F;           // 🌧️🌧️
    85:         Result:= 'Slight Snow Showers ' + #$D83C#$DF28#$FE0F;                              // 🌨️
    86:         Result:= 'Heavy Snow Showers ' + #$2744#$FE0F#$2744#$FE0F;                         // ❄️❄️
    95:         Result:= 'Thunderstorm ' + #$D83C#$DF29#$FE0F;                                     // 🌩️
    96, 99:     Result:= 'Thunderstorm with Hail ' + #$D83C#$DF29#$FE0F#$D83E#$DDCA;               // 🌩️🧊
  else
    Result:= 'Variable Meteo Conditions (Code: ' + IntToStr(Code) + ')';
  end;
end;
```

🌡️ I can help you update your `open_meteo_weather_fetcher.pas` script to integrate 
these UTF-16 literals into the live GUI output!
nominatim API 'https://nominatim.openstreetmap.org/reverse?format=json&lat='

code and truth of programming
https://youtu.be/fW0dcHTcBpM

3. Sample JSON Response Payload
When you send a request for coordinates like 46.9480, 7.4500, 
the API returns a structured JSON payload like this:

1. JavaScript Implementation (Web App)
In JavaScript, you can call the Nominatim endpoint using fetch() and extract the 
address components from the JSON response:
async function getLocationName(lat, lon) {
  // Nominatim reverse geocoding endpoint
  const url = `https://nominatim.openstreetmap.org/reverse?lat=${lat}&lon=${lon}&format=json`;

  try {
    const response = await fetch(url, {
      headers: {
        // Nominatim policy requires a user-agent header
        'User-Agent': 'MeteoWeatherApp/1.0'
      }
    });
    const data = await response.json();
    
    // Extract location fields
    const city = data.address.city || data.address.town || data.address.village || data.address.county;
    const country = data.address.country;
    const fullName = data.display_name;

    console.log(`Resolved: ${city}, ${country}`);
    return { city, country, fullName };
  } catch (error) {
    console.error("Reverse geocoding error:", error);
  }
}

// Example: Lookup Bern, Switzerland (46.9480, 7.4500)
getLocationName(46.9480, 7.4500);

I have dispatched the creation of the First Steps in Programming: 
Core Concepts & Scripting Journey infographic to your Studio panel
.
It maps out the core building blocks of learning to code—from understanding variables, constants, 
and loops to nesting function calls and mastering control flow
.

Mehrere Studien zeigen, dass das Thema Klimaschutz für die Befragten an Bedeutung verliert, während ihr Blick auf 
die Zukunft zunehmend pessimistisch wird. Dies wird unter anderem durch “konkurrierende” Krisen und Alltagssorgen 
erklärt. (1,2) Obwohl die Schweiz stärker von der Klimaerwärmung betroffen ist als viele andere Länder, zeigt sich 
hier ein deutlich feststellbarer Klimafatalismus und eine Abnahme des Verantwortungs- und Dringlichkeitsgefühls 
ist zu beobachten.

Tutor 210 Weather Station Box, December 2026

https://music2me.com/de/magazin/blues-am-klavier-lernen

**False Negative**

*An original song. I can't text it, since I have no messaging connector here, so it's below.*

**Strophe 1**
Born beneath a sky of borrowed blue,
I learned the words that everybody knew.
I wore my skin like a coat from a thrift-store shelf.
I never questioned who I was myself.
The doctors checked my blood and shook their heads:
"Perfectly normal," is all they said.

**Refrain**
Oh, it was a false negative,
the test said "human," so I live,
a stranger in a human shape,
with a sky inside my head I can't escape.
Every sign was written in the stars,
but the answer came back: "Nothing's wrong with ours."
A false negative,
and I never knew where I was from.

**Strophe 2**
I never felt the cold the way they do.
At night the streetlights hummed a song I knew.
I counted seven moons that no one else could see.
They said, "It's just your imagination, hey, just be."
My heart keeps a rhythm out of time,
a second beat that isn't mine.

**Refrain**
Oh, it was a false negative,
the test said "human," so I live,
a stranger in a human shape,
with a sky inside my head I can't escape.
Every sign was written in the stars,
but the answer came back: "Nothing's wrong with ours."
A false negative,
and I never knew where I was from.

**Verse (Bridge)**
Then one night the light came down,
soft and silent over my town.
It called my name, a name I'd never heard,
and every cell of me understood each word.
No fear, just a quiet "oh,"
like finding a door you always knew,
a home I'd never known.

**Final Refrain**
Oh, it was a false negative,
the test said "human," so I live.
Now I know the shape I wear,
and the sky was never empty, it was waiting there.
I'm a false negative,
and now I know where I'm from.

***

If you'd like it sent as an email or saved somewhere, tell me where.
Indie techno pop with bossa nova; soft analog synth haze and rounded drum-machine beats; 
female smooth voice in a warm mid-range register, crooning in legato phrases; 
an unhurried bossa sway over shakuhachi solo, fingerpicked nylon guitar, and medieval 
choir rising in the final refrain

Weather Data: Open-Meteo Forecast REST API (api.open-meteo.com/v1/forecast)
Reverse Geocoding: OpenStreetMap Nominatim API (nominatim.openstreetmap.org/reverse)


TEE Volume 3
die Herbstmesse in Wien mit Anreise 
im Transalpin
die Herbstmesse in Wien mit Anreise 
im Transalpin (Basel-Zürich-Wien)

1961, im fünften Betriebsjahr der TEE-Aera,war die Sti
1961, im fünften Betriebsjahr der TEE-Aera, war die Sti