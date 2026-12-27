import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _gold = Color(0xFFC5A15B);
const _ivory = Color(0xFFF5F0E5);
const _card = Color(0xFF20201D);

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key, required this.initialWeight, this.onWeightChanged});
  final double initialWeight;
  final ValueChanged<double>? onWeightChanged;
  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  SharedPreferences? _prefs;
  final _weight = TextEditingController();
  final _fat = TextEditingController();
  final _waist = TextEditingController();
  final _chest = TextEditingController();
  final _arm = TextEditingController();
  final _thigh = TextEditingController();
  final _exercise = TextEditingController();
  final _load = TextEditingController();
  final _reps = TextEditingController(text: '8');
  List<Map<String, dynamic>> weights = [];
  List<Map<String, dynamic>> strength = [];
  List<Map<String, dynamic>> photos = [];
  String period = 'Overall';
  bool loading = true;

  @override
  void initState() { super.initState(); _loadData(); }
  @override
  void dispose() {
    for (final c in [_weight,_fat,_waist,_chest,_arm,_thigh,_exercise,_load,_reps]) { c.dispose(); }
    super.dispose();
  }
  Future<void> _loadData() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString('novra_progress_v1');
    if (raw != null) {
      final d = jsonDecode(raw) as Map<String, dynamic>;
      weights = (d['weights'] as List? ?? []).map((e)=>Map<String,dynamic>.from(e as Map)).toList();
      strength = (d['strength'] as List? ?? []).map((e)=>Map<String,dynamic>.from(e as Map)).toList();
      photos = (d['photos'] as List? ?? []).map((e)=>Map<String,dynamic>.from(e as Map)).toList();
    }
    if (weights.isEmpty) weights.add({'date': _key(DateTime.now()), 'weight': widget.initialWeight, 'fat': null, 'waist': null, 'chest': null, 'arm': null, 'thigh': null});
    if (!mounted) return;
    setState(() { _prefs=p; loading=false; });
    widget.onWeightChanged?.call(_latestWeight);
  }
  String _key(DateTime d) => '${d.year}-${d.month.toString().padLeft(2,'0')}-${d.day.toString().padLeft(2,'0')}';
  double get _latestWeight => (weights.last['weight'] as num).toDouble();
  Future<void> _save() async => _prefs?.setString('novra_progress_v1', jsonEncode({'weights':weights,'strength':strength,'photos':photos}));
  Map<String,dynamic>? get _latest => weights.isEmpty ? null : weights.last;
  List<Map<String,dynamic>> get _visibleWeights {
    final now=DateTime.now();
    final days=period=='Weekly'?7:period=='Monthly'?30:99999;
    return weights.where((e) { final d=DateTime.tryParse(e['date'].toString()); return d!=null && now.difference(d).inDays<=days; }).toList();
  }
  Future<void> _addMeasurement() async {
    final w=double.tryParse(_weight.text.trim());
    if (w==null || w<25 || w>350) { _message('Enter a valid weight in kg (25–350).'); return; }
    double? read(TextEditingController c)=>double.tryParse(c.text.trim());
    final date=_key(DateTime.now());
    final entry=<String,dynamic>{'date':date,'weight':w,'fat':read(_fat),'waist':read(_waist),'chest':read(_chest),'arm':read(_arm),'thigh':read(_thigh)};
    setState(() { weights.removeWhere((e)=>e['date']==date); weights.add(entry); weights.sort((a,b)=>a['date'].toString().compareTo(b['date'].toString())); });
    await _save(); widget.onWeightChanged?.call(w);
    _weight.clear(); _fat.clear(); _waist.clear(); _chest.clear(); _arm.clear(); _thigh.clear();
  }
  Future<void> _addStrength() async {
    final name=_exercise.text.trim(), load=double.tryParse(_load.text.trim()), reps=int.tryParse(_reps.text.trim());
    if(name.isEmpty || load==null || load<0 || reps==null || reps<1) { _message('Enter exercise, load and reps.'); return; }
    setState(()=>strength.add({'date':_key(DateTime.now()),'name':name,'kg':load,'reps':reps}));
    await _save(); _exercise.clear(); _load.clear(); _reps.text='8';
  }
  Future<void> _addPhoto() async {
    try {
      final image=await ImagePicker().pickImage(source:ImageSource.gallery, imageQuality:88);
      if(image==null) return;
      final dir=await getApplicationDocumentsDirectory();
      final folder=Directory('${dir.path}/novra_progress_photos'); await folder.create(recursive:true);
      final dest='${folder.path}/${DateTime.now().millisecondsSinceEpoch}.jpg';
      await File(image.path).copy(dest);
      setState(()=>photos.add({'date':_key(DateTime.now()),'path':dest})); await _save();
    } catch (_) { _message('Could not add photo. Please try again.'); }
  }
  void _message(String s) { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(s))); }
  Widget _panel(String title, List<Widget> children) => Container(margin:const EdgeInsets.only(bottom:14),padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:_card,borderRadius:BorderRadius.circular(18),border:Border.all(color:_gold.withAlpha(75))),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:const TextStyle(color:_gold,fontWeight:FontWeight.bold,letterSpacing:1.2)),const SizedBox(height:13),...children]));
  Widget _field(String label,TextEditingController c,{String suffix=''}) => Padding(padding:const EdgeInsets.only(bottom:9),child:TextField(controller:c,keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:InputDecoration(labelText:label,suffixText:suffix,border:const OutlineInputBorder(),isDense:true)));
  @override
  Widget build(BuildContext context) {
    if(loading) return const Center(child:CircularProgressIndicator(color:_gold));
    final shown=_visibleWeights;
    final start=shown.isEmpty?_latestWeight:(shown.first['weight'] as num).toDouble();
    final change=_latestWeight-start;
    final latest=_latest;
    return ListView(padding:const EdgeInsets.all(18),children:[
      const Text('YOUR EVOLUTION',style:TextStyle(color:_ivory,fontSize:24,fontWeight:FontWeight.w800,letterSpacing:1.5)),
      const SizedBox(height:14),
      Row(children:[_stat('CURRENT WEIGHT','${_latestWeight.toStringAsFixed(1)} kg'),const SizedBox(width:10),_stat('CHANGE','${change>=0?'+':''}${change.toStringAsFixed(1)} kg')]),
      _panel('BODY COMPOSITION & MEASUREMENTS',[
        Text('Latest entry • ${latest?['date']??''}',style:const TextStyle(color:Colors.white54,fontSize:12)),
        Wrap(spacing:8,runSpacing:8,children:[_chip('Body fat',latest?['fat'],'%'),_chip('Waist',latest?['waist'],'cm'),_chip('Chest',latest?['chest'],'cm'),_chip('Arm',latest?['arm'],'cm'),_chip('Thigh',latest?['thigh'],'cm')]),
        const SizedBox(height:15),
        _field('Weight',_weight,suffix:'kg'),_field('Body fat (optional)',_fat,suffix:'%'),
        _field('Waist (optional)',_waist,suffix:'cm'),_field('Chest (optional)',_chest,suffix:'cm'),_field('Arm (optional)',_arm,suffix:'cm'),_field('Thigh (optional)',_thigh,suffix:'cm'),
        SizedBox(width:double.infinity,child:ElevatedButton(onPressed:_addMeasurement,child:const Text('SAVE TODAY\'S MEASUREMENTS'))),
      ]),
      _panel('WEIGHT TREND',[
        SegmentedButton<String>(showSelectedIcon:false,segments:const [ButtonSegment(value:'Weekly',label:Text('Week')),ButtonSegment(value:'Monthly',label:Text('Month')),ButtonSegment(value:'Overall',label:Text('All'))],selected:{period},onSelectionChanged:(s)=>setState(()=>period=s.first)),
        const SizedBox(height:15),
        if(shown.length<2) const Text('Add at least two dated weigh-ins to see your trend.',style:TextStyle(color:Colors.white60)) else SizedBox(height:170,child:CustomPaint(painter:_ProgressChart(shown.map((e)=>(e['weight'] as num).toDouble()).toList()),child:const SizedBox.expand())),
        Text('${shown.length} weigh-in(s) • average ${shown.isEmpty ? '—' : (shown.map((e)=>(e['weight'] as num).toDouble()).reduce((a,b)=>a+b)/shown.length).toStringAsFixed(1)} kg • change ${shown.length<2 ? '—' : '${((shown.last['weight'] as num).toDouble()-(shown.first['weight'] as num).toDouble()).toStringAsFixed(1)} kg'}',style:const TextStyle(color:Colors.white54,fontSize:11)),
        const SizedBox(height:14),
        const Text('BODY-FAT TREND',style:TextStyle(color:_gold,fontSize:11,fontWeight:FontWeight.bold,letterSpacing:1)),
        const SizedBox(height:8),
        Builder(builder:(context){ final bf=shown.where((e)=>e['fat'] is num).toList(); if(bf.length<2)return const Text('Log body-fat measurements on at least two dates to see this chart.',style:TextStyle(color:Colors.white54,fontSize:12)); return SizedBox(height:130,child:CustomPaint(painter:_ProgressChart(bf.map((e)=>(e['fat'] as num).toDouble()).toList()),child:const SizedBox.expand())); }),
      ]),
      _panel('STRENGTH PROGRESSION',[
        _field('Exercise name',_exercise),_field('Working weight',_load,suffix:'kg'),_field('Reps',_reps),
        SizedBox(width:double.infinity,child:OutlinedButton(onPressed:_addStrength,child:const Text('LOG PERFORMANCE'))),
        if(strength.isEmpty) const Text('Your logged lifts will appear here.',style:TextStyle(color:Colors.white54)),
        for(final name in strength.map((e)=>e['name'].toString()).toSet()) Builder(builder:(context){ final rows=strength.where((e)=>e['name']==name).toList(); if(rows.length<2)return const SizedBox.shrink(); return Padding(padding:const EdgeInsets.only(top:10),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('$name • load trend',style:const TextStyle(color:_ivory,fontSize:12)),SizedBox(height:90,child:CustomPaint(painter:_ProgressChart(rows.map((e)=>(e['kg'] as num).toDouble()).toList()),child:const SizedBox.expand()))])); }),
        for(final e in strength.reversed.take(12)) ListTile(dense:true,contentPadding:EdgeInsets.zero,title:Text(e['name'].toString(),style:const TextStyle(color:_ivory)),subtitle:Text(e['date'].toString(),style:const TextStyle(color:Colors.white54)),trailing:Text('${e['kg']} kg × ${e['reps']}',style:const TextStyle(color:_gold,fontWeight:FontWeight.bold))),
      ]),
      _panel('PROGRESS PHOTOS',[
        const Text('Photos stay on this device. Use consistent lighting, distance and pose when comparing.',style:TextStyle(color:Colors.white60,fontSize:12)),
        const SizedBox(height:10),OutlinedButton.icon(onPressed:_addPhoto,icon:const Icon(Icons.add_a_photo),label:const Text('ADD PHOTO')),
        if(photos.isEmpty) const Text('No progress photos yet.',style:TextStyle(color:Colors.white54)),
        if(photos.isNotEmpty) GridView.builder(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),itemCount:photos.length,gridDelegate:const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:3,crossAxisSpacing:8,mainAxisSpacing:8),itemBuilder:(c,i){final p=photos[photos.length-1-i];final f=File(p['path'].toString());return ClipRRect(borderRadius:BorderRadius.circular(10),child:f.existsSync()?Image.file(f,fit:BoxFit.cover):Container(color:Colors.black26,child:const Icon(Icons.broken_image)));}),
      ]),
    ]);
  }
  Widget _stat(String label,String value)=>Expanded(child:Container(padding:const EdgeInsets.all(14),decoration:BoxDecoration(color:_card,borderRadius:BorderRadius.circular(14)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(label,style:const TextStyle(color:Colors.white54,fontSize:10,letterSpacing:1)),const SizedBox(height:6),Text(value,style:const TextStyle(color:_ivory,fontSize:19,fontWeight:FontWeight.bold))])));
  Widget _chip(String label,dynamic value,String unit)=>Container(padding:const EdgeInsets.symmetric(horizontal:10,vertical:7),decoration:BoxDecoration(color:Colors.black26,borderRadius:BorderRadius.circular(9)),child:Text('$label  ${value==null?'—':'$value $unit'}',style:const TextStyle(color:_ivory,fontSize:12)));
}

class _ProgressChart extends CustomPainter {
  _ProgressChart(this.values); final List<double> values;
  @override void paint(Canvas canvas,Size size){
    if(values.length<2)return; final minV=values.reduce((a,b)=>a<b?a:b)-0.5; final maxV=values.reduce((a,b)=>a>b?a:b)+0.5; final span=(maxV-minV).abs()<0.01?1.0:maxV-minV;
    final grid=Paint()..color=Colors.white12..strokeWidth=1; for(int i=0;i<4;i++){final y=size.height*i/3;canvas.drawLine(Offset(0,y),Offset(size.width,y),grid);}
    final path=Path(); for(int i=0;i<values.length;i++){final x=size.width*i/(values.length-1);final y=size.height-(values[i]-minV)/span*size.height; if(i==0)path.moveTo(x,y);else path.lineTo(x,y);}
    canvas.drawPath(path,Paint()..color=_gold..strokeWidth=2.8..style=PaintingStyle.stroke..strokeCap=StrokeCap.round);
    for(int i=0;i<values.length;i++){final x=size.width*i/(values.length-1);final y=size.height-(values[i]-minV)/span*size.height;canvas.drawCircle(Offset(x,y),3.5,Paint()..color=_ivory);}
  }
  @override bool shouldRepaint(covariant _ProgressChart old)=>old.values!=values;
}
