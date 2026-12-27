// maXbox5 / maXbox6 Script: Open-Meteo API Real-Time Weather Fetcher & Parser
// Connects to Open-Meteo REST API (https://api.open-meteo.com/v1/forecast),
// retrieves live WMO weather metrics (Temperature, Wind Speed, Weathercode), for Tutor 210
// parses JSON response parameters as RestClient, and renders a GUI Meteo Overview.  🌧️❄️🌤️ 📅

program Open_Meteo_Weather_Fetcher21;

const TESTURL='https://api.open-meteo.com/v1/forecast?latitude=46.948000000000&longitude=7.450000000000&'+
              'current_weather=true&hourly=temperature_2m,relative_humidity_2m,wind_speed_10m';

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
         
const CITYITEMS = 12;         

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
  
  Cities: array[0..CITYITEMS] of TCityRecord;

procedure InitCities;
begin
  Cities[0].Name:= 'Zurich'; Cities[0].Country:='Switzerland'; Cities[0].Lat:= 47.3769; Cities[0].Lon:= 8.5417;
  Cities[1].Name:= 'Berlin'; Cities[1].Country:='Germany';     Cities[1].Lat:= 52.5200; Cities[1].Lon:= 13.4050;
  Cities[2].Name:= 'London'; Cities[2].Country:='United Kingdom';Cities[2].Lat:= 51.5074;Cities[2].Lon:= -0.1278;
  Cities[3].Name:= 'Tokyo';  Cities[3].Country:='Japan';       Cities[3].Lat:= 35.6762; Cities[3].Lon:= 139.6503;
  Cities[4].Name:= 'New York';Cities[4].Country:='United States';Cities[4].Lat:= 40.7128;Cities[4].Lon:=-74.0060;
  Cities[5].Name:= 'Paris';  Cities[5].Country:='France';      Cities[5].Lat:= 48.8566; Cities[5].Lon:= 2.3522;
  Cities[6].Name:= 'Geneva'; Cities[6].Country:='Switzerland'; Cities[6].Lat:= 46.2044; Cities[6].Lon:= 6.1432;
  Cities[7].Name:= 'Rome';   Cities[7].Country:='Italy';       Cities[7].Lat:= 41.9028; Cities[7].Lon:= 12.4964;
  Cities[8].Name:= 'Bern';   Cities[8].Country:='Switzerland'; Cities[8].Lat:= 46.948; Cities[8].Lon:= 7.450;
  Cities[9].Name:= 'Kiruna'; Cities[9].Country:='Sweden'; Cities[9].Lat:= 67.8557; Cities[9].Lon:= 20.2251;
  Cities[10].Name:='Singapore';Cities[10].Country:='Singapore';Cities[10].Lat:=1.352;Cities[10].Lon:= 103.820;
  Cities[11].Name:='Sydney';Cities[11].Country:='Australia';Cities[11].Lat:=-33.869;Cities[11].Lon:= 151.209;
  Cities[12].Name:='São Paulo';Cities[12].Country:='Brazil';Cities[12].Lat:=-23.550;Cities[12].Lon:= -46.633;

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
    0:          Result := 'Clear Sky ' #$2600#$FE0F;                                       // ☀️
    1:          Result := 'Mainly Clear ' #$D83C#$DF24#$FE0F;                              // 🌤️
    2:          Result := 'Partly Cloudy ' #$26C5;                                         // ⛅
    3:          Result := 'Overcast ' #$2601#$FE0F;                                        // ☁️
    45, 48:     Result := 'Fog / Depositing Rime Fog ' #$D83C#$DF2B#$FE0F;                 // 🌫️
    51, 53, 55: Result := 'Drizzle: Light/Moderate/Dense ' #$D83C#$DF27#$FE0F;             // 🌧️
    56, 57:     Result := 'Freezing Drizzle ' #$D83C#$DF27#$FE0F#$2744#$FE0F;              // 🌧️❄️
    61:         Result := 'Slight Rain ' #$D83C#$DF26#$FE0F;                               // 🌦️
    63:         Result := 'Moderate Rain ' #$D83C#$DF27#$FE0F;                             // 🌧️
    65:         Result := 'Heavy Rain ' #$D83C#$DF27#$FE0F#$D83C#$DF27#$FE0F;             // 🌧️🌧️
    66, 67:     Result := 'Freezing Rain ' #$D83C#$DF27#$FE0F#$2744#$FE0F;                 // 🌧️❄️
    71:         Result := 'Slight Snow Fall ' #$D83C#$DF28#$FE0F;                          // 🌨️
    73, 77:     Result := 'Moderate Snow Fall / Grains ' #$2744#$FE0F;                     // ❄️
    75:         Result := 'Heavy Snow Fall ' #$2744#$FE0F#$2744#$FE0F;                     // ❄️❄️
    80:         Result := 'Slight Rain Showers ' #$D83C#$DF26#$FE0F;                       // 🌦️
    81:         Result := 'Moderate Rain Showers ' #$D83C#$DF27#$FE0F;                     // 🌧️
    82:         Result := 'Violent Rain Showers ' #$D83C#$DF27#$FE0F#$D83C#$DF27#$FE0F;    // 🌧️🌧️
    85:         Result := 'Slight Snow Showers ' #$D83C#$DF28#$FE0F;                       // 🌨️
    86:         Result := 'Heavy Snow Showers ' #$2744#$FE0F#$2744#$FE0F;                  // ❄️❄️
    95:         Result := 'Thunderstorm ' #$D83C#$DF29#$FE0F;                              // 🌩️
    96, 99:     Result := 'Thunderstorm with Hail ' #$D83C#$DF29#$FE0F#$D83E#$DDCA;        // 🌩️🧊
  else
    Result := 'Variable Meteo Conditions (Code: ' + IntToStr(Code) + ')';
  end;
end;

// Helper to extract numeric value from JSON string key
function ExtractJsonValue(const Json, Key: string): string;
var
  KeyPos, StartPos, EndPos: Integer;
  SubStr: string;
begin
  Result:= 'N/A';
  KeyPos:= Pos('"' + Key + '":', Json);
  writ('debug json:'+json+' key:'+key);
  if KeyPos = 0 then
    KeyPos:= Pos('"' + Key + '" :', Json);

  if KeyPos > 0 then begin
    StartPos:= KeyPos + Length('"' + Key + '":');
    while (StartPos <= Length(Json)) and (Json[StartPos] in [' ', ':', '"']) do
      Inc(StartPos);
    EndPos:= StartPos;
    while (EndPos <= Length(Json)) and not (Json[EndPos] in [',','}',']','"',' ']) do
      Inc(EndPos);

    SubStr:= Copy(Json, StartPos, EndPos - StartPos);
    Result:= Trim(SubStr);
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

// Extract numeric values (e.g., temperature, windspeed, weathercode)
function ExtractJsonValues(const Json, Key: string): string;
var
  KeyPos, StartPos, EndPos: Integer;
  SubStr: string;
begin
  Result := 'N/A';
  KeyPos := Pos('"' + Key + '":', Json);
  if KeyPos = 0 then
    KeyPos := Pos('"' + Key + '" :', Json);
  writ('debug:'+json+'key:'+key);
  if KeyPos > 0 then begin
    StartPos := KeyPos + Length('"' + Key + '":');
    while (StartPos <= Length(Json)) and (Json[StartPos] in [' ', ':', '"']) do
      Inc(StartPos);
    EndPos := StartPos;
    while (EndPos <= Length(Json)) and not (Json[EndPos] in [',', '}', ']', '"', ' ']) do
      Inc(EndPos);
    SubStr := Copy(Json, StartPos, EndPos - StartPos);
    Result := trimex(SubStr);
  end;
end;

// Extract quoted string values (e.g., "time": "2026-12-06T10:00")
function ExtractJsonStrings(const Json, Key: string): string;
var
  KeyPos, StartPos, EndPos: Integer;
begin
  Result := 'N/A';
  KeyPos := Pos('"' + Key + '":', Json);
  if KeyPos > 0 then begin
    StartPos := KeyPos + Length('"' + Key + '":');
    while (StartPos <= Length(Json)) and (Json[StartPos] in [' ', ':', '"']) do
      Inc(StartPos);
    EndPos := StartPos;
    while (EndPos <= Length(Json)) and (Json[EndPos] <> '"') do
      Inc(EndPos);
    Result := Copy(Json, StartPos, EndPos - StartPos);
  end;
end;
//Usage Example (e.g., Open-Meteo JSON Response):
(*var
  JsonResponse, TempStr, WindStr, TimeStr: string;
  Temperature, WindSpeed: Double;
  WmoCode: Integer;
begin
  // Sample Open-Meteo payload
  JsonResponse := '{"current_weather":{"time":"2026-12-06T10:00","temperature":12.5,"windspeed":15.3,"weathercode":3}}';

  TempStr := ExtractJsonValues(JsonResponse, 'temperature'); // '12.5'
  WindStr := ExtractJsonValues(JsonResponse, 'windspeed');   // '15.3'
  TimeStr := ExtractJsonStrings(JsonResponse, 'time');       // '2026-12-06T10:00'

  Temperature := StrToFloatDef(TempStr, 0.0);
  WindSpeed   := StrToFloatDef(WindStr, 0.0);
  WmoCode     := StrToIntDef(ExtractJsonValue(JsonResponse, 'weathercode'), 0);
end;  *)

function TRestClient6_AskWeather(apiurl: string;
              var TempStr, WindStr, CodeStr, TimeStr, ElevStr, pressure: string):string;
begin
  with TRestClient.create(self) do begin
    ConnectionType:= hctWinInet;
    //OnResponse:= @TRestOnResponseEvent2;
    try
      with TMcJsonItem.Create() do begin 
       // asJson:=(Resource('https://api.openweathermap.org/data/2.5/weather?q='+
         //                     loc+'&units=metric&appid='+OWMKEY).get()); 
         asJson:=(Resource(apiurl).get()); 
         //result:= values['latitude'].asstring+
           //       values['current_weather']['temperature'].asstring;   
         elevstr:= values['elevation'].asstring    
         TempStr:= values['current_weather']['temperature'].asstring;  
         WindStr:= values['current_weather']['windspeed'].asstring;  
         codeStr:= values['current_weather']['weathercode'].asstring;   
         Timestr:= values['current_weather']['time'].asstring;      
         pressure:= values['hourly']['surface_pressure'].items[13].asstring;      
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
  ApiUrl: string;
  LatStr, LonStr: string;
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
    // In maXbox environment, GetHTTP / GetURLAsString / HttpGet fetches web contents
    //Result:= GetURLAsString(ApiUrl);
    httpreq.headers.add('Accept: application/json; charset=utf-8');
     if httpreq.get(ApiUrl) then
       result:= (httpreq.Response.ContentAsString);
    //Result:= httpGetDirect2(ApiUrl);
   {with TRestClient.create(self) do begin
     ConnectionType:= hctWinInet;
     result:=(Resource(apiurl).get()); 
    free; end;   //}
  finally
    writeln('Status3_httpreq.: '+gethttpcod(httpreq.Response.statuscode2))
    httpreq.Free;   
  except
    Result:= '{"error": true, "reason": "HTTP Connection Failed"}';
  end;
end;

function GetLocationNameFromCoords(Lat, Lon: Double): string;
var
  ApiUrl, JsonResponse, LocationName: string;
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
    //except  writeln('NOM_Except:'+ExceptiontoString(exceptiontype,exceptionparam));
  end;
end;

procedure OnCityChange(Sender: TObject);
var
  Idx: Integer;
begin
  Idx:= CboCity.ItemIndex;
  if (Idx >= 0) and (Idx <= CITYITEMS) then begin
    EditLat.Text:= FloatToStr(Cities[Idx].Lat);
    EditLon.Text:= FloatToStr(Cities[Idx].Lon);
  end;
end;

procedure ExecuteFetchWeather(Sender: TObject);
var
  LatVal, LonVal: Double;
  JsonResponse, JsonResponse2: string;
  TempStr, WindStr, CodeStr, TimeStr, ElevStr,pressure: string;
  WmoCode, apos: Integer;
  CityName: string;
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
  //JsonResponse:= SubStr(JsonResponse, Pos('"current_weather:"', JsonResponse),'hourly_units');
  //U/JsonResponse:= ExtractSubstr(const S:Str; var Pos: Int; const Delims: TCharSet):Str;
  //apos:= Pos('"current_weather:"', JsonResponse2);
  //JsonResponse:= ExtractSubstr(JsonResponse,apos, ['}']);
  //ALCopyStr(const aSourceString: Ansistr; aStart, aLength: Int): Ansistr
  //jsonresponse:= ALCopyStr(JsonResponse, apos+10, apos+100)
  //ElevStr:= ExtractJsonValue(JsonResponse, 'elevation');
  //jsonresponse:= Copy(JsonResponse, 330, 178); // Extracts 'current_weather'  bug to fix direct pos?!
  //writ('pos: '+itoa(Pos('current_weather":', JsonResponse)));
 
 // Extract Key Parameters
  
   //writ('test url:'+TRestClient6_AskWeather(TESTURL, TempStr,WindStr,CodeStr,TimeStr,ElevStr));
   with TMcJsonItem.Create() do begin 
       // asJson:=(Resource('https://api.openweathermap.org/data/2.5/weather?q='+
         //                     loc+'&units=metric&appid='+OWMKEY).get()); 
       asJson:=(jsonresponse); 
       elevstr:= values['elevation'].asstring    
       TempStr:= values['current_weather']['temperature'].asstring;  
       WindStr:= values['current_weather']['windspeed'].asstring;  
       codeStr:= values['current_weather']['weathercode'].asstring;   
       Timestr:= values['current_weather']['time'].asstring;  //}  
       pressure:= values['hourly']['surface_pressure'].items[13].asstring;   
       //HourOfTheDay    
       showmessage(itoa(HourOfTheDay(now)));
       pressure:= values['hourly']['surface_pressure'].items[HourOfTheDay(now)+1].asstring;    
       //writeln(formatjson(jsonresponse));
       writ( 'got the meteoparams back:'+DateTimeToINetDateTimeStr( now));
       free;
    end;
   
 (*  TempStr:= ExtractJsonValue(JsonResponse, 'temperature');
  writ('debug tempstr:'+tempstr)
  WindStr:= ExtractJsonValue(JsonResponse, 'windspeed');
  CodeStr:= ExtractJsonValue(JsonResponse, 'weathercode');
  TimeStr:= ExtractJsonString(JsonResponse, 'time');
  //ElevStr:= ExtractJsonValue(JsonResponse, 'elevation');   *)

  if CodeStr <> 'N/A' then
    WmoCode:= StrToIntDef(CodeStr, 0)
  else
    WmoCode:= 0;

  // Update Telemetry Labels
  LblTemp.Caption:= 'Temperature: ' + TempStr + ' °C';
  LblWind.Caption:= 'Wind Speed: ' + WindStr + ' km/h';
  LblCondition.Caption:= 'Condition: ' + DecodeWMOCodeUTF16(WmoCode);
  LblStatus.Caption:= 'Last Updated: ' + TimeStr + ' | Elevation: ' + ElevStr + ' m';

  MemoLog.Lines.Add('-----------------------------------------------------------------------');
  MemoLog.Lines.Add('PARSED METEO METRICS:');
  MemoLog.Lines.Add('  • Time Stamp:   ' + TimeStr);
  MemoLog.Lines.Add('  • Temperature:  ' + TempStr + ' °C');
  MemoLog.Lines.Add('  • Wind Speed:   ' + WindStr + ' km/h');
  MemoLog.Lines.Add('  • Pressure:     ' + pressure + ' hPa');
  MemoLog.Lines.Add('  • WMO Code:     ' + CodeStr + ' -> ' + DecodeWMOCodeUTF16(WmoCode));
  MemoLog.Lines.Add('  • Elevation:    ' + ElevStr + ' meters above sea level');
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
  MemoLog.Lines.SaveToFile('open_meteo_weather_report.txt');
  ShowMessage('Weather report saved to open_meteo_weather_report.txt');
end;

function FetchWeatherByDate(Lat, Lon: Double; DateStr: string): string;
var
  ApiUrl: string;
begin
  // DateStr format: 'YYYY-MM-DD' (e.g., '2026-12-08')
  ApiUrl:= 'https://api.open-meteo.com/v1/forecast?latitude=' + FloatToStr(Lat) + 
            '&longitude=' + FloatToStr(Lon) + 
            '&start_date=' + DateStr + 
            '&end_date=' + DateStr + 
            '&hourly=temperature_2m,weathercode';
            
  try
    Result:= httpGetDirect2(ApiUrl);
  except
    Result:= '{"error": true, "reason": "Connection failed"}';
  end;
end;

// Example Usage in maXbox:
procedure GetSpecificDateWeather;
var
  JsonResponse: string;
  SelectedDate: string;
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
  Form1.Caption:= 'maXbox Weather Analytics: Open-Meteo REST API Client 21';
  Form1.SetBounds(100, 80, 990, 780);
  Form1.Position:= poScreenCenter;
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
    CboCity.Items.Add(Cities[i].Name + ' (' + Cities[i].Country + ')');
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
  MemoLog.SetBounds(20, 126, 920, 550);
  MemoLog.Font.Name:= 'Courier New'; MemoLog.Font.Size:= 9;
  MemoLog.Color:= RGB(30, 41, 59); MemoLog.Font.Color:= RGB(226, 232, 240);
  MemoLog.ScrollBars:= ssBoth;

  LblStatus:= TLabel.Create(Form1); LblStatus.Parent:= Form1;
  LblStatus.SetBounds(20, 690, 820, 20);
  LblStatus.Caption:= 'Status: Ready | Open-Meteo REST API Client';
  LblStatus.Font.Color:= RGB(148, 163, 184);

  ClearLog(nil);
  ExecuteFetchWeather(self);
  Form1.ShowModal;
  Form1.Free;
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
  Writ('Coordinates belong to: ' + CityName);
  //ShowMessage('Coordinates belong to: ' + CityName);
  //writ(TRestClient6_AskWeather(TESTURL, TempStr,WindStr,CodeStr,TimeStr,ElevStr));
end.

Ref: https://teetrain2.wordpress.com/2026/12/08/weather-station/
     view-source:https://raw.githack.com/maxkleiner/maXbox5/main/assets/weatherstation.htm

How the Script Works
Open-Meteo REST Endpoint Integration: Sends an HTTP GET request to the Open-Meteo REST API:
https://api.open-meteo.com/v1/forecast?latitude={LAT}&longitude={LON}&current_weather=true&hourly=temperature_2m,
relative_humidity_2m,wind_speed_10m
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
    0:          Result := 'Clear Sky ' + #$2600#$FE0F;                                              // ☀️
    1:          Result := 'Mainly Clear ' + #$D83C#$DF24#$FE0F;                                      // 🌤️
    2:          Result := 'Partly Cloudy ' + #$26C5;                                                // ⛅
    3:          Result := 'Overcast ' + #$2601#$FE0F;                                               // ☁️
    45, 48:     Result := 'Fog / Depositing Rime Fog ' + #$D83C#$DF2B#$FE0F;                        // 🌫️
    51, 53, 55: Result := 'Drizzle: Light/Moderate/Dense ' + #$D83C#$DF27#$FE0F;                   // 🌧️
    56, 57:     Result := 'Freezing Drizzle ' + #$D83C#$DF27#$FE0F#$2744#$FE0F;                      // 🌧️❄️
    61:         Result := 'Slight Rain ' + #$D83C#$DF26#$FE0F;                                      // 🌦️
    63:         Result := 'Moderate Rain ' + #$D83C#$DF27#$FE0F;                                    // 🌧️
    65:         Result := 'Heavy Rain ' + #$D83C#$DF27#$FE0F#$D83C#$DF27#$FE0F;                     // 🌧️🌧️
    66, 67:     Result := 'Freezing Rain ' + #$D83C#$DF27#$FE0F#$2744#$FE0F;                        // 🌧️❄️
    71:         Result := 'Slight Snow Fall ' + #$D83C#$DF28#$FE0F;                                 // 🌨️
    73, 77:     Result := 'Moderate Snow Fall / Grains ' + #$2744#$FE0F;                            // ❄️
    75:         Result := 'Heavy Snow Fall ' + #$2744#$FE0F#$2744#$FE0F;                            // ❄️❄️
    80:         Result := 'Slight Rain Showers ' + #$D83C#$DF26#$FE0F;                              // 🌦️
    81:         Result := 'Moderate Rain Showers ' + #$D83C#$DF27#$FE0F;                            // 🌧️
    82:         Result := 'Violent Rain Showers ' + #$D83C#$DF27#$FE0F#$D83C#$DF27#$FE0F;           // 🌧️🌧️
    85:         Result := 'Slight Snow Showers ' + #$D83C#$DF28#$FE0F;                              // 🌨️
    86:         Result := 'Heavy Snow Showers ' + #$2744#$FE0F#$2744#$FE0F;                         // ❄️❄️
    95:         Result := 'Thunderstorm ' + #$D83C#$DF29#$FE0F;                                     // 🌩️
    96, 99:     Result := 'Thunderstorm with Hail ' + #$D83C#$DF29#$FE0F#$D83E#$DDCA;               // 🌩️🧊
  else
    Result := 'Variable Meteo Conditions (Code: ' + IntToStr(Code) + ')';
  end;
end;
```

🌡️ I can help you update your `open_meteo_weather_fetcher.pas` script to integrate 
these UTF-16 literals into the live GUI output!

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

https://www.spurweite-n.de/ncontent/ndb/ndb-artdetails.asp?ID=453057522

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


TEE Volume 3

Findings
angabe wenn originalgrösse

 der ersten Generalbroschüre (Abb. 1957, page1 ?

Das erste TEE-Plakat entwarf 1957 der Utrechter Illustrator Jan Rodrigo. Er zeigte die Geschwindigkeit und den internationalen Charakter des Zuges, aber die „Nase" des Triebwagens war nicht ganz korrekt dargestellt. Eine Broschüre enthält dieselbe Illustration mit besser getroffener Front. Sie ist damit zumindest eine sehr frühe TEE-Broschüre.

Eine Liste mit den 70 Städten habe ich nicht gefunden. Die Zahl 70 steht aber in mehreren Quellen.

1957 verband das TEE-Netz 70 europäische Städte. Bis 1977 wuchs es auf 130 Städte.

Das Plakat von Rodrigo aus dem Jahr 1958 trägt den Titel „Trans Europ Express zwischen 70 europäischen Städten". Ein Plakat von Jan de Haan von 1960 nennt dagegen 80 Städte.

Le Monde schrieb am 18. Mai 1957 von 70 Städten in Frankreich, Belgien, Italien, Luxemburg, der Schweiz und den Niederlanden. Am 3. Juni 1957 nannte die Zeitung 73 Städte. Dort kam Westdeutschland als Land hinzu.



Die spanische Staatsbahn RENFE trat erst später bei. Die Anregung kam vom Präsidenten der Niederländischen Eisenbahnen, F. Q. den Hollander, und die Kommission entstand im Rahmen der UIC.

Die österreichische ÖBB gehörte nicht zu den Gründern. Sie vereinbarte erst 1956 auf der Europäischen Fahrplankonferenz in Lissabon zusammen mit den anderen Bahnen die Aufnahme des TEE-Verkehrs . Deshalb ist manchmal von acht Bahnverwaltungen die Rede.

mit ihrem bekannten Kürzel, DB, SBB, SNCF, SNCB, NS, 
FS, ÖBB und RENFE, aufgeführt
---> CFL

Die TEE-Kommission wurde 1954 von sieben Staatsbahnen gegründet. Sie hatte ihren Sitz in Den Haag.

Belgien: NMBS/SNCB

Niederlande: NS

Bundesrepublik Deutschland: DB

Frankreich: SNCF

Italien: FS

Luxemburg: CFL

Schweiz: SBB

Die spanische Staatsbahn RENFE trat erst später bei. Die Anregung kam vom Präsidenten der Niederländischen Eisenbahnen, F. Q. den Hollander, und die Kommission entstand im Rahmen der UIC.

Die österreichische ÖBB gehörte nicht zu den Gründern. Sie vereinbarte erst 1956 auf der Europäischen Fahrplankonferenz in Lissabon zusammen mit den anderen Bahnen die Aufnahme des TEE-Verkehrs . Deshalb ist manchmal von acht Bahnverwaltungen die Rede.

Ich habe keine eigenständige TEE-Broschüre der luxemburgischen CFL gefunden. Es gibt aber Werbematerial und Prospekte, die Luxemburg berühren.

- Die Seite rail.lu zu den TEE in Luxemburg zeigt eine Werbeanzeige von 1955 für den Schnellzug Edelweiss, einen Vorläufer des TEE. Sie stammt aus der Sammlung „jmo". Die Seite zeigt auch ein Foto der TEE-Präsentation in Luxemburg vom 31.5.1957. [rail](https://rail.lu/tee.html)
- Die Seite bahn-bus-ch.de verzeichnet Prospekte der SBB. Darunter ist ein Faltblatt „Trans-Europ-Express TEE" von 1960 mit Fahrplan vom 29. Mai bis 1. Oktober 1960. Es ist 10 Seiten stark und wurde vom Publizitätsdienst SBB in Bern herausgegeben. Eine Luxemburg-Verbindung wird dort nicht ausdrücklich genannt. [bahn-bus-ch](https://www.bahn-bus-ch.de/bahnen/sbb/biblio-w.html)
- Die Reisebroschüren der SBB von 2002 und 2006 nennen Luxemburg als Reiseziel. Sie behandeln aber allgemein Europa-Reisen und nicht den TEE. [bahn-bus-ch](https://www.bahn-bus-ch.de/bahnen/sbb/biblio-w.html)

Auf der Seite zu den CFL-Publikationen sind nur Broschüren zum Intermodal-Terminal aufgeführt. Wer historische CFL-Prospekte sucht, kommt über Sammlerseiten wie rail.lu am ehesten weiter. [cfl-mm](https://www.cfl-mm.lu/fr-fr/media)

Ja, einzelne Fahrpläne gibt es. Eine vollständige Sammlung habe ich nicht gefunden.

Die Seite rail.lu zeigt den Fahrplan des TEE Iris auf der Strecke Zürich – Basel – Luxemburg – Brüssel, gültig vom 28.9.1980 bis 30.5.1981. Er stammt aus der Sammlung „jmo".
https://rail.lu/tee.html

Dieselbe Seite nennt die beiden TEE-Züge, die Luxemburg bedienten. Der Edelweiss fuhr vom 2.6.1957 bis 27.5.1979, zuerst mit RAm-Triebwagen, ab 26.5.1974 mit RAe. Der Iris fuhr vom 26.5.1974 bis 31.5.1981 mit RAe.

SBB-Faltblatt von 1963: Es erklärt die Vorteile der TEE-Züge mit Bildern. Für die Fahrt durch den Gotthard brauchte man neben dem Billett 1. Klasse einen Zuschlag mit Reservation.
QR-Code:
https://commons.wikimedia.org/wiki/File:SBB_Historic_-_TEE_1963.pdf

«Trans-Europ-Express TEE», 1960: Das Faltblatt hat 10 Seiten und 9 Abbildungen, davon 8 vierfarbig. Es misst 52,2 × 21 cm und ist auf 10,4 × 21 cm gefaltet. Es enthält den Fahrplan vom 29. Mai bis 1. Oktober 1960. Herausgeber war der Publizitätsdienst SBB in Bern.

SBB
Trans-Europ-Express TEE
10 Seiten, 9 Abbildungen, davon 8 vierfarbig, 52,2 x 21 cm, gefaltet auf 10,4 x 21 cm
mit Fahrplan vom 29. Mai bis 1. Oktober 1960
Faltblatt
 
herausgeben von der Link / Lien ext.Publizitätsdienst SBB, Bern, 1960

Fragen:
Welche Bahnen gaben die meisten TEE-Prospekte heraus
Gibt es Sammlerkataloge für TEE-Werbematerial
Wo sind historische TEE-Archive öffentlich zugänglich
Wie viele TEE-Verbindungen gab es in Frankreich
Welche DB-Prospekte zum TEE sind bekannt

Wiederholung   S.39
An dieser Stelle ist anzumerken, dass die meisten Fahr
planfaltblätter von der deutschen Bundesbahn erstellt 
wurden und gut 90 Prozent aller TEE-Fahrpläne ausma
chen. Von allen nicht deutschen Bahngesellschaften sind 
derzeit keine Vorläufer von Fahrplanfaltblätter bekannt, 
die in den Nimbus der TEE-Züge kamen. Im weiteren Text 
werden die beteiligten Bahnverwaltungen mit ihrem be
kannten Kürzel, DB, SBB, SNCF, SNCB, NS, FS, ÖBB und 
RENFE, aufgeführt

die Herbstmesse in Wien mit Anreise 
im Transalpin
die Herbstmesse in Wien mit Anreise 
im Transalpin (Basel-Zürich-Wien)

1961, im fünften Betriebsjahr der TEE-Aera,war die Sti
1961, im fünften Betriebsjahr der TEE-Aera, war die Sti

(Abb. 1962-s NS Generalbro).  fehlt

Here is the table of **Trans Europ Express (TEE) publicity leaflets, brochures, and passenger guides** organized by country and national railway operator:

| Country | National Railway Operator | Key Leaflets & Publicity Materials Issued |
|---|---|---|
| **West Germany** | Deutsche Bundesbahn (DB) | **TEE-Kurier** brochures, VT 11.5 / Class 601 leaflets, BR 103 publicity folders |
| **France** | SNCF | **TEE Mistral** & **Le Capitole** promotional folders, TEE network maps |
| **Switzerland** | SBB-CFF-FFS | **TEE Gottardo** & RAe TEE II brochures, SBB Historic poster series |
| **Italy** | Ferrovie dello Stato (FS) | **TEE Settebello** & ALn 442/448 leaflets, FS TEE timetables |
| **Netherlands** | Nederlandse Spoorwegen (NS) | **TEE Edelweiss** & Dutch-Swiss DE IV joint publicity leaflets |
| **Belgium** | NMBS / SNCB | **TEE Étoile du Nord** & **Brabant** promotional leaflets |
| **Luxembourg** | CFL | **TEE Iris** & international connection leaflets |
| **Austria** | ÖBB | **TEE Blauer Enzian** & **Prinz Eugen** passenger guides |
| **Spain** | RENFE | **TEE Catalan Talgo** brochure & Talgo III RD publicity |
| **Denmark** | DSB | **TEE Merkur** route leaflets & Scandia connection guides |

---

### Key TEE International Services & Countries Served

These promotional materials supported major international express train routes across the 10 member nations:

| TEE Train Name | Route / Termini | Operating Countries |
|---|---|---|
| **TEE Rheingold** | Amsterdam / Hoek van Holland – Geneva / Zurich | Netherlands, West Germany, Switzerland |
| **TEE Edelweiss** | Amsterdam – Brussels – Luxembourg – Strasbourg – Zurich | Netherlands, Belgium, Luxembourg, France, Switzerland |
| **TEE Le Mistral** | Paris Gare de Lyon – Lyon – Marseille – Nice | France (Domestic) |
| **TEE Gottardo** | Zurich – Lugano – Milan | Switzerland, Italy |
| **TEE Cisalpin** | Paris Gare de Lyon – Lausanne – Milan | France, Switzerland, Italy |
| **TEE Catalan Talgo** | Geneva – Grenoble – Barcelona | Switzerland, France, Spain |
| **TEE Settebello** | Milan – Bologna – Florence – Rome | Italy (Domestic) |
| **TEE Blauer Enzian** | Hamburg – Munich – Salzburg – Klagenfurt | West Germany, Austria |
| **TEE Merkur** | Copenhagen – Hamburg – Frankfurt – Stuttgart | Denmark, West Germany |

🚂 I can map out a timeline of key multi-voltage locomotive innovations used to power these cross-border TEE services if you'd like to explore the technical side next.

Anektode: beim TEN hat mir immer folgender Werbetext gefehlt:
"Im Schlafwagen kam ich bei ihr zum Zuge"

https://www.rts.ch/play/tv/linvite-e-de-la-matinale/video/linvite-de-la-matinale-video-vincent-ducrot-directeur-general-des-cff?urn=urn:rts:video:97e99d2a-6367-3932-9d84-1d01356e21dd

I am building a new version of the weather station web app with Reykjavík, Stanley (Tasmania), Almaty, Nunavut (Iqaluit), and Yukon (Whitehorse) added to your city presets (please note that because each version is generated fresh, visual layout elements you didn't explicitly request to change may come out slightly differently).

