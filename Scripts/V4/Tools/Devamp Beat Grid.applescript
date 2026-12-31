property SCRIPT_ID : "qlab.action.devamp-beat-grid"
property SCRIPT_VERSION : "1.0.0"
property SCRIPT_DESCRIPTION : "Adds slice markers at fixed beat intervals."
property SEPARATE_PROCESS : false
property SCRIPT_AUTHOR : "Antonio Nunes"
property URL : "https://github.com/antoniondc/Qlab-Scripts"
property QLAB_COMPATIBILITY : "4.7+"
property REQUIRES_PERMISSIONS : "Automation (QLab)"
property DEPENDENCIES : "Applescript Utilities.scpt 1.15.1+, Python 3 and FFmpeg for analysis"

property qsBoundID : missing value
-- QLab 4.7 • Grade fixa em segundos do arquivo original
on checkCue(c)
	tell application id "com.figure53.QLab.4"
		if (q type of c) is not in {"Audio", "Video"} then error "Selecione um cue Audio ou Video."
		if running of c or loaded of c then error "Pare e descarregue o cue antes de editar."
		if (count of (slice markers of c)) > 0 then error "Já existem slices. Para testar, duplique o cue e limpe os slices da cópia."
		if (last slice infinite loop of c) or (last slice play count of c is not 1) then error "O cue já tem repetições configuradas."
		if rate of c is not 1 then error "Use um cue com rate 1 para conferir o BPM."
		if start time of c is not 0 then error "Use uma cópia com Start Time em zero."
		return {uniqueID of c, POSIX path of (file target of c as alias), end time of c}
	end tell
end checkCue

on run
	set modeUtils to my loadQLabUtilities()
	set actionContext to modeUtils's beginExecution(4, true, false)
	if actionContext is missing value then return
	set qsBoundID to item 2 of actionContext
	tell application id "com.figure53.QLab.4" to set picked to selected of (first workspace whose unique id is qsBoundID)
	if (count picked) is not 1 then error "Selecione apenas um cue Audio ou Video."
	set original to my checkCue(item 1 of picked)
	set {cueID, audioPath, limitSec} to original
	set tempo to 120
	set anchorMS to 0
	set infoText to "Grade fixa • modo manual"
	if button returned of (display dialog audioPath buttons {"Cancelar", "Manual", "Analisar"} default button 3 cancel button 1) is "Analisar" then
		try
			set cmd to "export PATH=/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin; python3 -c " & quoted form of my detector() & " " & quoted form of audioPath
			set resultLines to paragraphs of (do shell script cmd)
			set tempo to (item 1 of resultLines as integer) / 1000
			set anchorMS to item 2 of resultLines as integer
			set infoText to "Ataques próximos de " & item 3 of resultLines & " de ~" & item 4 of resultLines & " pulsos. Confira também metade ou dobro do BPM."
		on error why
			display dialog why buttons {"Cancelar", "Manual"} cancel button 1
		end try
	end if
	set tempo to (text returned of (display dialog (infoText & return & "BPM constante (use o separador decimal do Mac)") default answer (tempo as text))) as real
	if tempo < 10 or tempo > 500 then error "Use de 10 a 500 BPM."
	set anchorMS to (text returned of (display dialog "Início da grade em ms desde o começo do arquivo. Para compassos, indique o tempo 1. O detector estima um pulso, sem identificar o compasso." default answer (anchorMS as text))) as real
	if anchorMS < 0 or anchorMS ≥ limitSec * 1000 then error "Início fora do cue."
	set strideBeats to (text returned of (display dialog "Quantos tempos entre cortes? 1 por batida, 4 por compasso em 4/4, 16 a cada quatro compassos em 4/4." default answer "4")) as real
	if strideBeats < 1 or strideBeats mod 1 is not 0 then error "Informe um número inteiro positivo."
	set spacing to strideBeats * 60 / tempo
	set cuts to {}
	repeat with k from 0 to 2000
		set t to anchorMS / 1000 + k * spacing
		if t ≥ limitSec - 0.001 then exit repeat
		if k is 2000 then error "Grade muito extensa. Aumente o intervalo."
		if t ≥ 0.001 then
			using terms from application id "com.figure53.QLab.4"
				set end of cuts to {time:t, playCount:1}
			end using terms from
		end if
	end repeat
	if cuts is {} then error "Nenhum corte dentro do cue."
	display dialog (audioPath & return & tempo & " BPM • " & (count cuts) & " cortes sem loop" & return & "Origem " & anchorMS & " ms • intervalo " & spacing & " s") buttons {"Cancelar", "Aplicar"} cancel button 1 default button 1
	tell application id "com.figure53.QLab.4"
		set picked to selected of (first workspace whose unique id is qsBoundID)
		if (count picked) is not 1 then error "Seleção alterada."
		set c to item 1 of picked
		if my checkCue(c) is not original then error "O cue mudou."
		set slice markers of c to cuts
		if (count of (slice markers of c)) is not (count cuts) then error "Confira os cortes no QLab. A quantidade gravada divergiu."
	end tell
end run

on detector()
	return "
import array, math, subprocess, sys
# 5 ms frames. Measure positive changes in log energy.
try:
    audio = subprocess.check_output(['ffmpeg','-v','error','-nostdin','-i',sys.argv[1],
        '-map','0:a:0','-vn','-af','aresample=8000:first_pts=0',
        '-t','180','-ac','1','-ar','8000','-f','s16le','-'],stderr=subprocess.PIPE)
except subprocess.CalledProcessError:
    sys.exit('Sem faixa de áudio legível. Use o modo manual para informar BPM e início da grade.')
samples = array.array('h', audio)
flux = []
prev = 0
for i in range(0,len(samples)-39,40):
    energy = math.log1p(sum(x*x for x in samples[i:i+40])/40000)
    flux.append(max(0,energy-prev))
    prev = energy
n = len(flux)
peaks = []
for i in range(n):
    if flux[i] > 0.35 and flux[i] == max(flux[max(0,i-10):i+11]):
        peaks.append((i,flux[i]))
if len(peaks)<8:
    sys.exit('Poucos ataques para estimar o BPM. Use o modo manual.')
peaks = sorted(peaks,key=lambda p:-p[1])[:max(8,n//50)]
# Vote for regular intervals, then refine over the full excerpt.
def corr(d):
    return sum(w*max(flux[i+d-2:i+d+3]) for i,w in peaks if i+d<n)
lag = max(range(64,201),key=lambda d:corr(d)+0.6*corr(2*d)+0.4*corr(3*d))
def fit(period):
    bins = [0.0]*round(period)
    for i,w in peaks:
        bins[round(i%period)%len(bins)] += w
    scores = [sum((5-abs(k))*bins[(j+k)%len(bins)] for k in range(-4,5)) for j in range(len(bins))]
    return max(scores),period,scores.index(max(scores))
score,p,phase = max(fit(lag+k/100) for k in range(-250,251))
aligned = [i for i,w in peaks if abs(math.remainder(i-phase,p))<4]
beats = [round((i-phase)/p) for i in aligned]
mean = sum(beats)/len(beats)
center = sum(aligned)/len(aligned)
variance = sum((b-mean)**2 for b in beats)
if not variance:
    sys.exit('Sem pulsação regular.')
p = sum((b-mean)*(i-center) for b,i in zip(beats,aligned))/variance
anchor = max(0,center+(min(beats)-mean)*p)
print(round(12000000/p),round(anchor*5),len(set(beats)),round(n/p),sep=chr(10))
"
end detector

on loadQLabUtilities()
	global QS_LINK_LIBRARY
	set linkedLib to missing value
	try
		set linkedLib to QS_LINK_LIBRARY
	end try
	if linkedLib is not missing value then
		linkedLib's requireLibraryVersion("1.15.1")
		return linkedLib
	end if
	set rel to "Script Libraries:Qlab:Applescript Utilities.scpt"
	try
		set p to ((path to library folder from user domain as text) & rel) as alias
	on error
		set p to ((path to library folder from local domain as text) & rel) as alias
	end try
	set lib to load script p
	if not (lib's requireLibraryVersion("1.15.1")) then error "Utilities 1.15.1 required"
	return lib
end loadQLabUtilities
