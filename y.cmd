@set @x=0 /*
@echo off
chcp 65001 >nul
setlocal
:: Данный скрипт предназначен исключительно для законных целей: скачивания
:: собственного контента пользователя, контента, на который пользователь имеет
:: явное разрешение правообладателя, а также общедоступных материалов,
:: не защищённых техническими средствами защиты авторских прав (ТСЗАП).
:: Использование скрипта для обхода ТСЗАП (в том числе DRM видеохостингов)
:: является нарушением ст. 1299 ГК РФ независимо от целей пользователя.
:: Cкрипт не содержит кода для обхода DRM и иных технических средств защиты.
:: Скачиваются потоки, доступные для обычного просмотра.
:: Бремя доказывания законности скачивания и использования каждого
:: конкретного видео полностью лежит на пользователе.
:: Автор скрипта не несёт ответственности за его неправомерное использование.
:: Значение имеет только последняя версия скрипта. Вся история изменений
:: содержимого GitHub Pages публично доступна через git log.
:: Скрипт распространяется как есть ("as is"). Каждый пользователь адаптирует
:: его под свои задачи и самостоятельно отвечает за законность использования
:: (см. дисклеймер выше). Автор может помочь с настройкой скрипта и разбором
:: регулярных выражений, но только для законных сценариев: собственный контент,
:: контент с разрешения правообладателя, открытые потоки. Вопросы, связанные 
:: с обходом DRM, платного или иным образом ограниченного контента, не поддерживаются
:: Договор публичной оферты на оказание услуг технической поддержки.docx: https://disk.yandex.ru/i/9S5LApHY89QuDg
set VideoURL=https://www.1tv.ru/sport/chempionat-rossii-po-figurnomu-kataniyu-2027/vse-video/pokazatelnye-vystupleniya-chempionat-rossii-po-figurnomu-kataniyu-2027
set head=
set suffix=
set series=%%(series)s. 
call :set_template
set format=b
set enable_format_recommendations=1
set test_prev_downloaded=1
set extension=mkv
set AppPath=%yt-dlp_repository%\yt-dlp.cmd
set VideoURL=%VideoURL:vkvideo.ru/live-=vkvideo.ru/video-%
if not exist %AppPath% set AppPath=yt-dlp.exe
::echo "%VideoURL%" | findstr /r "\.1tv\.ru/" >nul && set AppPath=yt-dlp.exe
if not -%1- == -- (set format=%1 & set enable_format_recommendations=0)
set tempFileName=%random%.tmp
call %AppPath% -o "%%template:.!=%%" --windows-filenames --socket-timeout 45 --print-to-file filename %%tempFileName%% --skip-download %%VideoURL%%
if not errorlevel 0 if exist %tempFileName% del /q %tempFileName%
if exist %tempFileName% goto :normal_process
:: после редизайна сайта smotrim.ru
for /f "tokens=1,2,3,4 delims=," %%i in ('cscript /nologo /e:javascript "%~dpnx0" %tempFileName% /GetSmotrimData:"%VideoURL%"') do if not "%%i" == "" set new_url="%%i"&set id=%%j&set json_url=%%k&set duration=%%l
if not defined new_url goto :firsttv
set /p title=<%tempFileName%
set template=%head%%title% [+%id%]%suffix%.%extension%
if exist %tempFileName% del /q %tempFileName%
set filename="%template:.!=%.txt"
echo %VideoURL% > %filename%
echo. >> %filename%
echo %json_url% >> %filename%
echo %new_url% >> %filename%
set VideoURL=%new_url%
echo. >> %filename%
call %AppPath% --socket-timeout 45 --print formats_table %VideoURL% >> %filename%
cscript /nologo /e:javascript "%~dpnx0" %filename%
if %test_prev_downloaded% == 1 call :is_prev_downloaded %filename%
if -%1- == ---- exit /b
start "yt-dlp: smotrim" %comspec% /c %AppPath% -k -o "%template%" --replace-in-metadata "title" "playlist" "%title%" --windows-filenames --remux-video %extension% --concurrent-fragments 10 --socket-timeout 45 --abort-on-unavailable-fragment --exec "pause " --embed-metadata --postprocessor-args "Metadata+ffmpeg:-metadata duration_string=%duration%" --format %format% %VideoURL%
exit /b
:firsttv
:: после редизайна сайта 1tv.ru
for /f "tokens=1,2,3,4 delims=~" %%i in ('cscript /nologo /e:javascript "%~dpnx0" %tempFileName% /GetFirstTVData:"%VideoURL%"') do if not "%%i" == "" set new_url="%%i"&set id=%%j&set json_url=%%k&set duration=%%l
if not defined new_url exit /b
set /p title=<%tempFileName%
set template=%head%%title% [+%id%]%suffix%.%extension%
if exist %tempFileName% del /q %tempFileName%
set filename="%template:.!=%.txt"
echo %VideoURL% > %filename%
echo. >> %filename%
echo %json_url% >> %filename%
echo %new_url% >> %filename%
set VideoURL=%new_url%
echo. >> %filename%
call %AppPath% --socket-timeout 45 --print formats_table %VideoURL% >> %filename%
cscript /nologo /e:javascript "%~dpnx0" %filename%
if %test_prev_downloaded% == 1 call :is_prev_downloaded %filename%
if -%1- == ---- exit /b
start "yt-dlp: 1tv" %comspec% /c %AppPath% -k -o "%template%" --replace-in-metadata "title" "master" "%title%" --windows-filenames --remux-video %extension% --concurrent-fragments 10 --socket-timeout 45 --abort-on-unavailable-fragment --exec "pause " --embed-metadata --postprocessor-args "Metadata+ffmpeg:-metadata duration_string=%duration%" --format %format% %VideoURL%
exit /b
:normal_process
cscript /nologo /e:javascript "%~dpnx0" %tempFileName%
set /p filename=<%tempFileName%
set processed_series=%filename:!.=!%
if not "%processed_series%" == "%filename%" (setlocal enabledelayedexpansion & set series=!series:~0,-2! & setlocal disabledelayedexpansion & call :set_template & set filename=%processed_series%)
set filename_without_series=%filename:NA. =%
if not "%filename_without_series%" == "%filename%" (set series=& call :set_template & set filename=%filename_without_series%)
setlocal enabledelayedexpansion
set filename=!filename:.mp4=.%extension%!
set filename=!filename:.webm=.%extension%!.txt
setlocal disabledelayedexpansion
echo %VideoURL% > "%filename%" && del /q %tempFileName%
cscript /nologo /e:javascript "%~dpnx0" "%filename%"
call %AppPath% --socket-timeout 45 --print "<%%%%(webpage_url_domain)s:%%%%(uploader)s>" %%VideoURL%% >> "%filename%"
cscript /nologo /e:javascript "%~dpnx0" "%filename%" /toUTF-8:1
echo.>> "%filename%"
setlocal enabledelayedexpansion
set right_filename_to_call=!filename:%%=%%%%!
setlocal disabledelayedexpansion
call :size "%right_filename_to_call%"
set tempsize=%filesize%
call %AppPath% --socket-timeout 45 --print formats_table %%VideoURL%% >> "%filename%"
if not errorlevel 0 exit /b
call :size "%right_filename_to_call%"
if %tempsize% == %filesize% exit /b
for /f %%i in ('cscript /nologo /e:javascript "%~dpnx0" "%filename%" /FORMATRECOMMENDATIONS:%enable_format_recommendations%') do if defined enable_format_recommendations if "%enable_format_recommendations%" == "1" if not "%%i" == "" set format=%%i
if %test_prev_downloaded% == 1 call :is_prev_downloaded "%right_filename_to_call%"
if -%1- == ---- exit /b
rem --limit-rate 8.5M
start "yt-dlp: %VideoURL%" %comspec% /c %AppPath% -k -o "%template%" --split-chapters --postprocessor-args "SplitChapters+ffmpeg:-map_metadata -1" --video-multistreams --audio-multistreams --windows-filenames --remux-video %extension% --concurrent-fragments 10 --socket-timeout 45 --abort-on-unavailable-fragment --exec "pause " --embed-metadata --format %format% %VideoURL%
:set_template
set template=%head%%series%%%(title)s [%%(id)s]%suffix%.%%(ext)s
exit /b
:is_prev_downloaded
set script=.\Search.js
if not exist %script% exit /b
wscript.exe %script% %1
if errorlevel 2 exit
exit /b
:size
set filesize=%~z1
goto:eof */

// Описание работы скрипта на основании подготовленного видео о скачивании с его помошью (с размышлениями о юридических тонкостях при этом),
// статьи в Дзене у меня, также текстов скриптов (там ещё про получение оглавления папки с видеофайлами)
// в Алисе Про: https://alicepro.yandex.ru/expert/projects/5f35ee4ef1a511f081018e7d0d775479
// (этот вариант описательного ИИ может использоваться только на территории Российской Федерации и Республики Беларусь)
// Ссылка на свежий вариант этого батника у меня на GitHub: https://kvk-2015.github.io/y.cmd
// У меня на компьютере установлена кодировка utf-8, если нужно, чтобы скрипт корректно выполнял поиск по регулярным выражениям на кирилице,
// сохраните его в кодировке Windows-1251, если она установлена на вашем компьютере
// Есть батник для скачивания и последующего обновления с GitHub Pages сразу в этой кодировке (и некоторыми патчами):
// https://kvk-2015.github.io/Обновить%20скрипты%20для%20скачивания%20видео.cmd

var fso = new ActiveXObject("Scripting.FileSystemObject"), fName = "", newText = "", WshShell = new ActiveXObject("WScript.Shell"), url, id, json_url;
var CodePagesTestsDone = false, CodePages = [], q_mark = decodeURIComponent("%EF%BC%9F"), ellipsis = decodeURIComponent("%E2%80%A6");
var re_process_marks = new RegExp("([!" + q_mark + ellipsis + "])\\.(\\s)", "g");
var lines, lineIndex, line, oExec, double_quotes = decodeURIComponent("%EF%BC%82"), colon = decodeURIComponent("%EF%BC%9A");
if(url=WSH.Arguments.Named.Item("GetSmotrimData")){var duration = "", s = "", is_debug = false, anons_flag = 0;
    if(!/:\/\/smotrim\.ru.*\/.*video[\/=](\d+)$/.test(url))WSH.Quit();
    with(str=new ActiveXObject("ADODB.Stream")){Type=2; Mode=3;}
    oExec = WshShell.Exec((json_url='curl.exe --silent --raw "https://player-api.smotrim.ru/api/v1/video/' + (id=RegExp.$1)) + '"');
    while(!oExec.Status || !oExec.StdOut.AtEndOfStream)lines = oExec.StdOut.ReadAll().replace(/(["}\d\]]|null),(["{\[])/g, "$1,\n$2").split("\n");
    for(lineIndex in lines){
        if(!/"/.test(line=lines[lineIndex]))continue; s += line + "\r\n";
        if(/"anonsConfig"/.test(line))anons_flag = 1; else anons_flag--;
        if(/"title":\s*"(.+)"(?:,|$)/.test(line) && anons_flag)newText += ". " + encodeName(RegExp.$1);
        if(!new_url && /"m3u8":\s*"(.*episode[^"]+)"/.test(line))var new_url = RegExp.$1;
        if(!duration && /"duration":\s*(\d+)/.test(line))duration = toTimeString(RegExp.$1);
    }
    if(is_debug)fso.CreateTextFile("smotrim_json.txt", true, true).Write(s);
    if(new_url && id && json_url && duration)WSH.echo(new_url + "," + id + "," + json_url.slice(25) + "," + duration);
    if(newText)newText = newText.slice(2).replace(re_process_marks, "$1$2").replace(/(\.{3})\./g, "$1");
}
if(url=WSH.Arguments.Named.Item("GetFirstTVData")){var duration = "", s = "", is_debug = false;
    var split_cmd = "@echo off\r\nchcp 65001 >nul\r\n:: Сохраните скрипт в кодировке utf-8 без BOM, а затем запустите с параметром, чтобы разбить видео на фрагменты\r\n", chapter = [], episodes = false;
    if(!/:\/\/.*?1tv\.ru\//.test(url))WSH.Quit();
    oExec = WshShell.Exec('curl.exe --silent --raw "' + url + '"');
    while(!oExec.Status || !oExec.StdOut.AtEndOfStream)if(!/<meta property="ya:ovs:content_id" content="(\d+):.*"\/>/.test(oExec.StdOut.ReadAll()))WSH.Quit();
    with(str=new ActiveXObject("ADODB.Stream")){Type=2; Mode=3;}
    oExec = WshShell.Exec((json_url='curl.exe --silent --raw "https://www.1tv.ru/video_materials.json?video_id=' + (content_id=RegExp.$1)) + '"');
    while(!oExec.Status || !oExec.StdOut.AtEndOfStream)lines = oExec.StdOut.ReadAll().replace(/(["}\d\]]|null),(["{\[])/g, "$1,\n$2").split("\n");
    for(lineIndex in lines){
        if(!/"/.test(line=lines[lineIndex]))continue; s += line + "\r\n";
        if(!id && /"id":\s*(\d+)(?:,|$)/.test(line))id = RegExp.$1;
        if(/"type":"application\/x-mpegURL"},/.test(line) && cur_url && !new_url)var new_url = cur_url;
        if(!newText && /"title":\s*"(.+)"(?:,|$)/.test(line))newText = encodeName(RegExp.$1);
        if(/"src":\s*"([^"]+)"/.test(line))var cur_url = RegExp.$1;
        if(!duration && /"duration":\s*(\d+)/.test(line))duration = toTimeString(RegExp.$1);
        if(!chapter_count && /"episodes":\[\{/.test(line)){episodes = true; var chapter_count = 1}
        if(episodes){
            if(/"name":"([^"]+)"/.test(line))chapter.push(encodeName(RegExp.$1));
            if(/"from":([^,]+),/.test(line))chapter.push(""+parseInt(RegExp.$1, 10)-1);
            if(/"to":([^,]+),/.test(line)){
                split_cmd += 'ffmpeg -ss ' + toTimeString(chapter[1]) + ' -to ' + toTimeString(RegExp.$1) +
                ' -i %1 -acodec copy -vcodec copy -sn -map_metadata -1 "' + ("000" + chapter_count++).slice(-3) + ' ' + chapter[0] + '.ts"\r\n';
                chapter = [];
            }
            if(/\],$/.test(line))episodes = false;
        }
    }
    if(is_debug)fso.CreateTextFile("firsttv_json.txt", true, true).Write(s);
    if(chapter_count)fso.CreateTextFile("firsttv_split.cmd", true, true).Write(split_cmd);
    if(new_url && id && json_url && duration)WSH.echo(new_url + "~" + id + "~" + json_url.slice(25) + "~" + duration);
    if(newText)newText = newText.replace(re_process_marks, "$1$2").replace(/(\.{3})\./g, "$1");
}
function toTimeString(duration){
    var dI = parseInt(duration, 10);
    var HH = Math.floor(dI/3600); dI -= HH * 3600;
    var MM = Math.floor(dI/60); dI -= MM * 60;
    return "" + HH + ":" + ("0" + MM).slice(-2) + ":" + ("0" + dI).slice(-2);
}
function encodeName(s){
    return decodeURIComponent(encodeURIComponent(s).replace(/(?:%EF%BF%BD){2}/g, "..")).replace(/\?/g, q_mark).replace(/\\"/g, double_quotes).replace(/:/g, colon);
}
if(WSH.Arguments.Unnamed.Count && (fso.FileExists(fName=WSH.Arguments.Unnamed(0)) || newText)){
    if(1*WSH.Arguments.Named.Item("toUTF-8")){
        oExec = WshShell.Exec('reg.exe query "HKLM\\SYSTEM\\CurrentControlSet\\Control\\Nls\\CodePage" -v ACP');
        var Windows_codepage = getCodepageName(oExec);
    } else Windows_codepage = "UTF-8";
    with(new ActiveXObject("ADODB.Stream")){Type=2; Mode=3;
        if(!newText){Open(); Charset=Windows_codepage; LoadFromFile(fName); Position=0; newText=ReadText().replace(/(?:\s*<[^:]*:NA>)?\s*$/g, ""); Close()}
        newText = ((isTemp=/^\d+\.tmp$/.test(fName)) ? newText.replace(/\(/g, "{").replace(/\)/g, "}") : newText.replace(/ *\r\n|\n(\r\n)?/g, "\r\n$1"));
        if(fso.FileExists(fName))fso.DeleteFile(fName);
        Open(); Charset="UTF-8"; Position=0; WriteText(newText + (isTemp ? "" : "\r\n")); SaveToFile(fName); Close();
    }
}
if(1*WSH.Arguments.Named.Item("FORMATRECOMMENDATIONS") && newText){
    var lines = newText.split("\r\n"), recommended_audio_format = "", recommended_video_format = "", recommended_format = "";
    var audio_regexp = "", video_regexp = "", regexp = "", page_specific = {
        "AM_Live,interviews_on_vkvideo":[/:\/\/vkvideo\.ru\/video-(?:21732035|20648295|35758136|223018263|127058105)_/,
                                        /(^hls\S+_2\D\S*)\s/, /(^hls\S+)\s.+\D[14-9]\d{2,3}x\d+\s+(?:2[45]|30) \|/],
        "vkvideo.ru:Mobile-Review.com": [/<vkvideo\.ru:Mobile-Review\.com>/, /(^hls\S+_2\D\S*)\s/, /(^hls\S+)\s.+1920x1080\s+25 \|/],
        "rutube.ru:Константин Кулаков": [/<rutube\.ru:Константин Кулаков>/, /(^default-\S+)\s/]
    }
    for(lineIndex in lines){
        line = lines[lineIndex];
        if(lineIndex<=1)for(var i in page_specific)if(page_specific[i][0].test(line))
            if(page_specific[i].length==3){audio_regexp = page_specific[i][1]; video_regexp = page_specific[i][2]; break}
            else {regexp = page_specific[i][1]; break}
        if(regexp && regexp.test(line))recommended_format = RegExp.$1;
        else if(!audio_regexp && !video_regexp && /(^\S+)\s+mp4\s+1920x1080\s+25\D.*m3u8\s+\|\s+(?:unknown\s+unknown|avc1[.\d]+\s+mp4a[.\d]+)(?:\s|$)/.test(line))recommended_format = RegExp.$1;
        if(/audio only/.test(line)){
            if(audio_regexp){if(audio_regexp.test(line))recommended_audio_format = RegExp.$1}
            else if(/(^hls\S+)\s/.test(line))recommended_audio_format = RegExp.$1;
            else if(!/^hls/.test(recommended_audio_format) && /(^\S+)\s+m4a/.test(line))recommended_audio_format = RegExp.$1;
        } else if(/video only/.test(line)){
            if(video_regexp){if(video_regexp.test(line))recommended_video_format = RegExp.$1}
            else if(/(^hls\S+)\s/.test(line))recommended_video_format = RegExp.$1;
            else if(!/^hls/.test(recommended_video_format) && /(^\S+)\s+mp4\s+1920x1080\s+.*avc1/.test(line))recommended_video_format = RegExp.$1;
        }
    }
    if(recommended_format)WSH.echo(recommended_format);
    else WSH.echo(recommended_audio_format && recommended_video_format ? recommended_audio_format + "+" + recommended_video_format : "");
}

function getCodepage(oExec){
    while(!oExec.Status || !oExec.StdOut.AtEndOfStream){
        var new_codepage = /^[\s\S]*(?:REG_SZ|:)\s+(\S+)\s*$/.test(oExec.StdOut.ReadAll()) ? RegExp.$1 : "";
    }
    return new_codepage;
}

function getCodepageName(oExec){
    var commandHead = 'reg.exe query "HKCR\\MIME\\Database\\Codepage\\', codepage, WebCharset;
    oExec = WshShell.Exec(commandHead + (codepage = getCodepage(oExec)) + '" -v BodyCharset'); var tempCodepageName = getCodepage(oExec);
    oExec = WshShell.Exec(commandHead + codepage + '" -v WebCharset'); return (WebCharset = getCodepage(oExec)) ? WebCharset : tempCodepageName;
}
function DosToWin(dosString){
    var result;
    if(!CodePagesTestsDone){
        var oExec = WshShell.Exec('cmd.exe /c chcp');   var DOS_codepage = getCodepageName(oExec);
        oExec = WshShell.Exec('reg.exe query "HKLM\\SYSTEM\\CurrentControlSet\\Control\\Nls\\CodePage" -v ACP');    var Windows_codepage = getCodepageName(oExec);
        if(DOS_codepage != Windows_codepage)CodePages = [DOS_codepage, Windows_codepage];
        CodePagesTestsDone = true;
    }
    if(!CodePages.length)return dosString;
    with(str){
        Open();
        Charset = CodePages[1];
        WriteText(dosString);
        Position = 0;
        Charset = CodePages[0];
        result = ReadText();
        Close();
    }
    return result;
}