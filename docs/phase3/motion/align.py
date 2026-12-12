import re, json, subprocess
SCRIPT = {
1: "بُص على الطبق ده كويس… الأكل ده سليم، ولسه ينفع يتاكل. بس بعد ساعة… هيبقى في الزبالة.",
2: "في سنة 2022 بس، العالم رمى أكتر من مليار طن أكل. يعني تقريبًا خُمس الأكل اللي بيوصل للناس بيترمي. والبيوت لوحدها بترمي ما يعادل أكتر من مليار وجبة… كل يوم.",
3: "وفي نفس الوقت، فيه أكتر من 783 مليون إنسان في العالم بيناموا جعانين. الأكل موجود… بس مش بيوصل للي محتاجه.",
4: "وإحنا سألنا 80 شخص هنا في مصر: 70% منهم قالوا إنهم بيرموا أكل كل أسبوع على الأقل. والأسباب؟ بنعمل أكل أكتر من اللازم، وبننسى تاريخ الصلاحية، ومفيش طريقة سهلة نوصّل بيها الأكل الزيادة لحد محتاجه.",
5: "والأكل اللي بيترمي مش بس فلوس ضايعة… ده مسؤول عن لحد 10% من الانبعاثات اللي بتسخّن كوكبنا.",
6: "عشان كده عملنا Waste2Worth. أبلكيشن واحد بيحوّل الأكل اللي كان هيترمي… لقيمة.",
7: "Waste2Worth بيجمع كل أطراف الحكاية في مكان واحد: المطعم أو السوبر ماركت أو حتى البيت اللي عنده أكل زيادة، والجمعية الخيرية اللي محتاجاه، والسواق اللي هيوصّله، والأدمن اللي متابع كل حاجة. وكل واحد ليه شاشات معمولة مخصوص ليه.",
8: "لو إنت صاحب مطعم، هتعرف حالة مخزنك في لمحة. كل صنف عليه لون حسب صلاحيته: أخضر تمام، برتقاني خلّي بالك، أحمر الحق. والذكاء الاصطناعي بيقولك أنهي صنف خطر إنه يترمي، وبيتوقع الطلب على الأسبوع الجاي… عشان تجهّز على قد اللي هيتباع بس.",
9: "ولو صنف قرّب يخلص، الأبلكيشن بيقترح عليك خصم مناسب عشان يتباع. ولو مش هيتباع؟ بضغطة واحدة تتبرع بيه، والأبلكيشن بيرشّحلك أنسب جمعية: محتاجة نوع الأكل ده، وقريبة منك، وتقدر تستقبله… وبيقولك ليه اختارها.",
10: "ولو عندك شوية بيض وطماطم وجبنة ومش عارف تعمل بيهم إيه؟ اسأل الشيف. بيقترح عليك وصفات بالعربي من الحاجات اللي عندك فعلًا.",
11: "لو إنت جمعية خيرية، هيوصلك عرض التبرع على طول: فيه الأكل، والكمية، وآخر ميعاد للاستلام. توافق بضغطة، وتتابع التبرع خطوة بخطوة لحد ما يوصلك.",
12: "والسواق بيشوف مهام التوصيل المتاحة ويقبل اللي يناسبه. وقبل ما يستلم، لازم يعمل فحص سلامة للأكل: الحرارة، والتغليف، وحالة الأكل. ومن غير ما الفحص يعدّي… الاستلام مقفول. وبعدها: استلم، في الطريق، اتسلّم.",
13: "والأدمن عنده لوحة تحكم كاملة: كام كيلو اتنقذ وكام اترمى، وأداء نماذج الذكاء الاصطناعي، وتنبيهات لو فيه مشكلة، ومراجعة الجمعيات قبل ما تستقبل أي تبرع.",
14: "والنتيجة؟ على بيانات طلبات حقيقية، التوقع بتاعنا قلّل الأكل اللي بيتعمل زيادة عن اللزوم بنسبة 32.6%. ونموذج الذكاء الاصطناعي بيعرف الأصناف المعرّضة للهدر بدقة حوالي 89%. ومع كل وجبة بتتنقذ، بنوفّر انبعاثات كانت هتطلع على الفاضي.",
15: "Waste2Worth… من الهدر لقيمة. الأكل الزيادة عندك… ممكن يكون وجبة عند حد محتاجها.",
}
def phrases(s):
    parts = re.split(r'(?<=[،,.…؟:])\s+', s.strip())
    return [p for p in parts if p]
def weight(p):  # spoken length proxy: letters + digits count more
    p2 = re.sub(r'[^\w%]', '', p)
    return len(p2) + 3 * len(re.findall(r'\d', p)) + (6 if '%' in p else 0)
def speech_segments(f):
    out = subprocess.run(['ffmpeg', '-i', f, '-af', 'silencedetect=n=-38dB:d=0.12', '-f', 'null', '-'], capture_output=True, text=True).stderr
    dur = float(subprocess.run(['ffprobe', '-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', f], capture_output=True, text=True).stdout)
    ss = [float(x) for x in re.findall(r'silence_start: ([\d.]+)', out)]; se = [float(x) for x in re.findall(r'silence_end: ([\d.]+)', out)]
    segs, cur = [], 0.0
    for a, b in zip(ss, se + [dur] * (len(ss) - len(se))):
        if a > cur + .05: segs.append((cur, a))
        cur = b
    if cur < dur - .05: segs.append((cur, dur))
    return segs, dur
res = {}
for i, s in SCRIPT.items():
    ph = phrases(s); w = [weight(p) for p in ph]; W = sum(w)
    segs, dur = speech_segments(f'vo/{i:02d}.wav')
    sp = sum(b - a for a, b in segs)
    gaps = [b for a, b in segs]  # possible phrase starts: segment starts
    starts_seg = [a for a, b in segs]
    def real(st):  # speech-time -> real time
        acc = 0
        for a, b in segs:
            if acc + (b - a) >= st: return a + (st - acc)
            acc += b - a
        return dur
    out, acc = [], 0
    for k, p in enumerate(ph):
        t = real(acc / W * sp)
        near = min(starts_seg, key=lambda x: abs(x - t))
        if abs(near - t) < .6: t = near
        out.append(round(t, 2)); acc += w[k]
    res[i] = {'t': out, 'p': ph, 'segs': [(round(a, 2), round(b, 2)) for a, b in segs]}
    print(i, round(dur, 1), list(zip(out, [p[:22] for p in ph])))
json.dump({k: v['t'] for k, v in res.items()}, open('phrase_times.json', 'w'), ensure_ascii=False)
json.dump(res, open('align_debug.json', 'w'), ensure_ascii=False)
