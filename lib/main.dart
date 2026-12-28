import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

void main() => runApp(const SandboxApp());

class SandboxApp extends StatelessWidget {
  const SandboxApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData.dark(useMaterial3: true).copyWith(
      scaffoldBackgroundColor: const Color(0xff101722),
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xffe6c653), brightness: Brightness.dark),
    ),
    home: const WorkshopPage(),
  );
}

enum Tool { sand, water, stone, wood, fire, boiler, engine, generator, pipe, conveyor, eraser }
enum Cell { empty, sand, water, stone, wood, fire, steam }
class Machine {
  Machine(this.kind, this.x, this.y);
  final Tool kind; final int x, y;
  double heat = 0, angle = 0, power = 0;
}
class WorkshopPage extends StatefulWidget {
  const WorkshopPage({super.key});
  @override State<WorkshopPage> createState() => _WorkshopPageState();
}
class _WorkshopPageState extends State<WorkshopPage> {
  static const int w=120,h=72, cell=8;
  late List<List<Cell>> grid;
  final List<Machine> machines=[];
  Tool selected=Tool.sand;
  bool running=true;
  double energy=0, zoom=1;
  Offset pan=Offset.zero, last=Offset.zero;
  Timer? timer; int tick=0;
  final rng=Random();
  @override void initState(){super.initState();grid=List.generate(h,(_)=>List.filled(w,Cell.empty));for(int x=8;x<39;x++)grid[48][x]=Cell.stone;machines..add(Machine(Tool.boiler,13,45))..add(Machine(Tool.engine,22,45))..add(Machine(Tool.generator,32,45));timer=Timer.periodic(const Duration(milliseconds:65),(_){if(running){step();}setState((){});});}
  @override void dispose(){timer?.cancel();super.dispose();}
  bool inside(int x,int y)=>x>=0&&y>=0&&x<w&&y<h;
  void step(){
    tick++;
    for(int y=h-2;y>0;y--){for(int n=0;n<w;n++){final x=tick.isEven?n:w-1-n;final v=grid[y][x];if(v==Cell.sand){if(grid[y+1][x]==Cell.empty){grid[y+1][x]=v;grid[y][x]=Cell.empty;}else if(rng.nextBool()){final d=rng.nextBool()?1:-1;if(inside(x+d,y+1)&&grid[y+1][x+d]==Cell.empty){grid[y+1][x+d]=v;grid[y][x]=Cell.empty;}}}else if(v==Cell.water||v==Cell.steam){final dy=v==Cell.water?1:-1;if(inside(x,y+dy)&&grid[y+dy][x]==Cell.empty){grid[y+dy][x]=v;grid[y][x]=Cell.empty;}else{final d=rng.nextBool()?1:-1;if(inside(x+d,y)&&grid[y][x+d]==Cell.empty){grid[y][x+d]=v;grid[y][x]=Cell.empty;}else if(v==Cell.steam&&rng.nextDouble()<.02)grid[y][x]=Cell.empty;}}else if(v==Cell.fire){for(int yy=-1;yy<=1;yy++)for(int xx=-1;xx<=1;xx++){if(inside(x+xx,y+yy)&&grid[y+yy][x+xx]==Cell.wood&&rng.nextDouble()<.04)grid[y+yy][x+xx]=Cell.fire;}if(rng.nextDouble()<.025)grid[y][x]=Cell.empty;}}}
    for(final m in machines){if(m.kind==Tool.boiler){bool fire=false;for(int yy=max(0,m.y-2);yy<min(h,m.y+4);yy++)for(int xx=max(0,m.x-2);xx<min(w,m.x+4);xx++){if(grid[yy][xx]==Cell.fire)fire=true;}m.heat=(m.heat+(fire ? 0.018 : -0.007)).clamp(0.0,1.0).toDouble();if(m.heat>.1&&inside(m.x+2,m.y-1)&&grid[m.y-1][m.x+2]==Cell.empty&&rng.nextDouble()<.5)grid[m.y-1][m.x+2]=Cell.steam;}else if(m.kind==Tool.engine){final hot=machines.any((b)=>b.kind==Tool.boiler&&(b.x-m.x).abs()<11&&b.heat>.35);m.angle+=hot ? 0.13 : 0.01;}else if(m.kind==Tool.generator){m.power=machines.any((b)=>b.kind==Tool.engine&&(b.x-m.x).abs()<12&&machines.any((q)=>q.kind==Tool.boiler&&q.heat>.35))?4:0;}}
    energy=machines.fold(0.0,(a,m)=>a+m.power);
  }
  void place(Offset local,Size size){final p=(local-pan-Offset(20,18))/(cell*zoom);final x=p.dx.floor(),y=p.dy.floor();if(!inside(x,y))return;setState((){if(selected==Tool.eraser){grid[y][x]=Cell.empty;machines.removeWhere((m)=>(m.x-x).abs()<3&&(m.y-y).abs()<3);}else if([Tool.boiler,Tool.engine,Tool.generator,Tool.pipe,Tool.conveyor].contains(selected)){if(!machines.any((m)=>m.x==x&&m.y==y))machines.add(Machine(selected,x,y));}else{grid[y][x]=switch(selected){Tool.sand=>Cell.sand,Tool.water=>Cell.water,Tool.stone=>Cell.stone,Tool.wood=>Cell.wood,Tool.fire=>Cell.fire,_=>Cell.empty};}});}
  String label(Tool t)=>switch(t){Tool.sand=>'Песок',Tool.water=>'Вода',Tool.stone=>'Камень',Tool.wood=>'Дерево',Tool.fire=>'Огонь',Tool.boiler=>'Котёл',Tool.engine=>'Двигатель',Tool.generator=>'Генератор',Tool.pipe=>'Труба',Tool.conveyor=>'Конвейер',Tool.eraser=>'Ластик'};
  IconData icon(Tool t)=>switch(t){Tool.sand=>Icons.grain,Tool.water=>Icons.water_drop,Tool.stone=>Icons.terrain,Tool.wood=>Icons.forest,Tool.fire=>Icons.local_fire_department,Tool.boiler=>Icons.local_fire_department,Tool.engine=>Icons.settings,Tool.generator=>Icons.bolt,Tool.pipe=>Icons.linear_scale,Tool.conveyor=>Icons.conveyor_belt,Tool.eraser=>Icons.cleaning_services};
  @override Widget build(BuildContext context)=>Scaffold(body:SafeArea(child:Column(children:[
    Padding(padding:const EdgeInsets.fromLTRB(14,10,14,8),child:Row(children:[const Icon(Icons.precision_manufacturing,color:Color(0xffe6c653)),const SizedBox(width:8),const Expanded(child:Text('SANDBOX: ENGINEERING',style:TextStyle(fontWeight:FontWeight.w900,letterSpacing:1.2))),Text('⚡ ${energy.toStringAsFixed(1)} kW',style:const TextStyle(color:Color(0xffe6c653),fontWeight:FontWeight.bold))])),
    Expanded(child:LayoutBuilder(builder:(context,c)=>GestureDetector(
      onScaleStart:(d){last=d.focalPoint;},
      onScaleUpdate:(d){setState((){if(d.pointerCount>1){zoom=(zoom*d.scale).clamp(.55,2.4);}else if(d.focalPointDelta.distance>0){pan+=d.focalPointDelta;}});},
      onTapDown:(d)=>place(d.localPosition,c.biggest),
      child:ClipRect(child:CustomPaint(size:c.biggest,painter:WorldPainter(grid,machines,pan,zoom))),
    ))),
    Container(padding:const EdgeInsets.fromLTRB(8,8,8,10),decoration:const BoxDecoration(color:Color(0xff192332),border:Border(top:BorderSide(color:Color(0xff334155)))),child:Column(children:[
      Row(children:[Text(running?'СИМУЛЯЦИЯ ЗАПУЩЕНА':'ПАУЗА',style:const TextStyle(fontSize:11,color:Color(0xffaab7c8))),const Spacer(),TextButton.icon(onPressed:()=>setState(()=>running=!running),icon:Icon(running?Icons.pause:Icons.play_arrow),label:Text(running?'ПАУЗА':'ПУСК')),TextButton(onPressed:()=>setState((){grid=List.generate(h,(_)=>List.filled(w,Cell.empty));machines.clear();energy=0;}),child:const Text('ОЧИСТИТЬ'))]),
      SizedBox(height:76,child:ListView(scrollDirection:Axis.horizontal,children:Tool.values.map((t)=>Padding(padding:const EdgeInsets.only(right:6),child:InkWell(onTap:()=>setState(()=>selected=t),borderRadius:BorderRadius.circular(12),child:Container(width:72,padding:const EdgeInsets.all(7),decoration:BoxDecoration(color:selected==t?const Color(0xff594d24):const Color(0xff243144),borderRadius:BorderRadius.circular(12),border:Border.all(color:selected==t?const Color(0xffe6c653):Colors.transparent)),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[Icon(icon(t),color:selected==t?const Color(0xffffdf69):const Color(0xffc1ccda),size:22),const SizedBox(height:4),Text(label(t),maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(fontSize:10))]))))).toList())),
    ]))
  ])));
}
class WorldPainter extends CustomPainter{
  WorldPainter(this.grid,this.machines,this.pan,this.zoom);
  final List<List<Cell>> grid;final List<Machine> machines;final Offset pan;final double zoom;
  @override void paint(Canvas canvas,Size size){canvas.drawRect(Offset.zero&size,Paint()..color=const Color(0xff0d1420));canvas.save();canvas.translate(20+pan.dx,18+pan.dy);canvas.scale(zoom);final line=Paint()..color=const Color(0xff1a2738)..strokeWidth=.5;for(int x=0;x<=120;x+=5)canvas.drawLine(Offset(x*8.0,0),Offset(x*8.0,576),line);for(int y=0;y<=72;y+=5)canvas.drawLine(Offset(0,y*8.0),Offset(960,y*8.0),line);
    final colors={Cell.sand:const Color(0xffe7c45d),Cell.water:const Color(0xff388fd1),Cell.stone:const Color(0xff758397),Cell.wood:const Color(0xffa66c43),Cell.fire:const Color(0xffff713d),Cell.steam:const Color(0xffc2d0df)};
    for(int y=0;y<72;y++)for(int x=0;x<120;x++){final v=grid[y][x];if(v!=Cell.empty)canvas.drawRect(Rect.fromLTWH(x*8.0+1,y*8.0+1,6,6),Paint()..color=colors[v]!);}
    for(final m in machines){final p=Offset(m.x*8.0,m.y*8.0);final paint=Paint()..color=const Color(0xff586b82);if(m.kind==Tool.boiler){canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(p.dx,p.dy,32,32),const Radius.circular(5)),paint);canvas.drawRect(Rect.fromLTWH(p.dx+7,p.dy+7,18,18),Paint()..color=Color.lerp(const Color(0xff46576b),const Color(0xffff9c3d),m.heat)!);}else if(m.kind==Tool.engine){canvas.drawRect(Rect.fromLTWH(p.dx,p.dy+7,38,22),paint);final center=p+const Offset(19,18);canvas.drawCircle(center,12,Paint()..color=const Color(0xffe6c653));canvas.drawCircle(center,8,Paint()..color=const Color(0xff26364a));canvas.drawLine(center,center+Offset(cos(m.angle)*10,sin(m.angle)*10),Paint()..color=Colors.white..strokeWidth=2);}else if(m.kind==Tool.generator){canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(p.dx,p.dy,32,30),const Radius.circular(4)),Paint()..color=const Color(0xff348b79));canvas.drawCircle(p+const Offset(25,6),3,Paint()..color=m.power>0?const Color(0xffffdf69):Colors.grey);}else{canvas.drawRect(Rect.fromLTWH(p.dx,p.dy+12,32,9),paint);}}
    canvas.restore();}
  @override bool shouldRepaint(covariant WorldPainter old)=>true;
}
