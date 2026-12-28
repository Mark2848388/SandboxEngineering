import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';

void main()=>runApp(const SandboxApp());

class Mat {
 static const empty=0,sand=1,water=2,stone=3,wood=4,fire=5,dirt=6,oil=7,gas=8,coal=9,smoke=10,ash=11,steam=12,ice=13,lava=14,iron=15,copper=16,gold=17,glass=18,steel=19,plastic=20,rubber=21,acid=22,oxygen=23,hydrogen=24,uranium=25,waste=26,pipe=27,wire=28,boiler=29,turbine=30,engine=31,generator=32,spark=33,brick=34,grass=35,snow=36,salt=37,mud=38,obsidian=39,battery=40,fan=41;
 static const names=['Ластик','Песок','Вода','Камень','Дерево','Огонь','Земля','Нефть','Бензин','Уголь','Дым','Пепел','Пар','Лёд','Лава','Железо','Медь','Золото','Стекло','Сталь','Пластик','Резина','Кислота','Кислород','Водород','Уран','Радиоотходы','Труба','Провод','Котёл','Турбина','ДВС','Генератор','Искра','Кирпич','Трава','Снег','Соль','Грязь','Обсидиан','Батарея','Вентилятор'];
 static const colors=[Color(0x00000000),Color(0xFFE9B95D),Color(0xFF399BE8),Color(0xFF858D9B),Color(0xFF92552F),Color(0xFFFF713D),Color(0xFF76513A),Color(0xFF252B35),Color(0xFFDBB64D),Color(0xFF303039),Color(0xFF777E89),Color(0xFF9A9186),Color(0xFFB8DCEB),Color(0xFFBDEBFA),Color(0xFFFF572D),Color(0xFF9BA7B4),Color(0xFFB96B42),Color(0xFFFFD65A),Color(0xFF9DDDE4),Color(0xFF596575),Color(0xFFB65A9C),Color(0xFF4A9A75),Color(0xFFB7D34C),Color(0xFFB9E6A3),Color(0xFFB5D9F0),Color(0xFF9BDB4B),Color(0xFF78943C),Color(0xFF536B7D),Color(0xFFFFC45B),Color(0xFF8A6545),Color(0xFF6D9DB9),Color(0xFFB96D42),Color(0xFFE0B85A),Color(0xFFFFD45B),Color(0xFF9A6853),Color(0xFF57944A),Color(0xFFE2F1FA),Color(0xFFE9E2C8),Color(0xFF85634D),Color(0xFF343B50),Color(0xFF7BCB65),Color(0xFF5C9DA7)];
 static const solids={stone,wood,iron,copper,gold,glass,steel,plastic,rubber,uranium,pipe,wire,boiler,turbine,engine,generator,brick,obsidian,battery,fan};
 static const liquids={water,oil,gas,acid,lava,mud},gases={smoke,steam,oxygen,hydrogen};
 static bool burns(int v)=>[wood,oil,gas,coal,plastic,rubber,grass,hydrogen].contains(v);
 static bool machine(int v)=>v>=boiler&&v<=generator||v==battery||v==fan;
}

class SandboxApp extends StatelessWidget{
 const SandboxApp({super.key});
 @override Widget build(BuildContext context)=>MaterialApp(debugShowCheckedModeBanner:false,theme:ThemeData.dark(useMaterial3:true).copyWith(scaffoldBackgroundColor:const Color(0xFF10131B),colorScheme:const ColorScheme.dark(primary:Color(0xFF9BE36D),surface:Color(0xFF1A202B))),home:const SandboxScreen());
}
class SandboxScreen extends StatefulWidget{
 const SandboxScreen({super.key});
 @override State<SandboxScreen> createState()=>_SandboxScreenState();
}
class _SandboxScreenState extends State<SandboxScreen>{
 static const w=100,h=150;
 final cells=List<int>.filled(w*h,0),temp=List<double>.filled(w*h,20),power=List<int>.filled(w*h,0);
 final rng=math.Random();Timer? timer;int selected=Mat.sand,frame=0,brush=3;bool paused=false;
 int id(int x,int y)=>y*w+x;
 bool inside(int x,int y)=>x>=0&&x<w&&y>=0&&y<h;
 int at(int x,int y)=>inside(x,y)?cells[id(x,y)]:Mat.stone;
 bool free(int x,int y)=>inside(x,y)&&at(x,y)==Mat.empty;
 void put(int x,int y,int v){if(inside(x,y)){cells[id(x,y)]=v;if(v==Mat.fire)temp[id(x,y)]=650;}}
 @override void initState(){super.initState();timer=Timer.periodic(const Duration(milliseconds:45),(_){if(mounted&&!paused){step();setState((){});}});}
 @override void dispose(){timer?.cancel();super.dispose();}
 void step(){
  frame++;
  // Fire: fuel-dependent spread, smoke, steam, ash-like cooling and water extinguishing.
  for(int y=1;y<h-1;y++)for(int x=1;x<w-1;x++){
   final i=id(x,y),v=cells[i];
   if(v==Mat.fire){
    temp[i]=math.max(100.0,temp[i]-rng.nextDouble()*8).toDouble();
    if(rng.nextInt(16)==0){cells[i]=Mat.smoke;temp[i]=170;}
    for(int dy=-1;dy<=1;dy++)for(int dx=-1;dx<=1;dx++){
     if(dx==0&&dy==0)continue;final ni=id(x+dx,y+dy),n=cells[ni];
     if(Mat.burns(n)&&rng.nextInt(n==Mat.gas?2:n==Mat.wood?4:7)==0){cells[ni]=Mat.fire;temp[ni]=650;}
     if(n==Mat.water&&rng.nextInt(3)==0){cells[ni]=Mat.steam;temp[ni]=120;}
     if(n==Mat.ice&&rng.nextInt(3)==0){cells[ni]=Mat.water;temp[ni]=30;}
    }
   }else if(v==Mat.lava){
    temp[i]=1100;
    for(int dy=-1;dy<=1;dy++)for(int dx=-1;dx<=1;dx++){final ni=id(x+dx,y+dy),n=cells[ni];if(Mat.burns(n)&&rng.nextInt(3)==0){cells[ni]=Mat.fire;temp[ni]=700;}if(n==Mat.water){cells[ni]=Mat.steam;temp[ni]=130;}}
   }else if(v!=Mat.empty){
    temp[i]+=(20-temp[i])*.006;
    if(v==Mat.uranium){temp[i]=math.max(35,temp[i]).toDouble();if(rng.nextInt(1000)==0&&free(x+1,y))put(x+1,y,Mat.waste);}
    if(v==Mat.water&&temp[i]<-2)cells[i]=Mat.ice;
    if(v==Mat.ice&&temp[i]>3)cells[i]=Mat.water;
    if(v==Mat.steam&&temp[i]<65)cells[i]=Mat.water;
    if(v==Mat.acid){for(final p in [id(x+1,y),id(x-1,y),id(x,y+1),id(x,y-1)]){final n=cells[p];if([Mat.wood,Mat.stone,Mat.dirt,Mat.iron,Mat.copper].contains(n)&&rng.nextInt(20)==0){cells[p]=Mat.empty;cells[i]=Mat.mud;break;}}}
   }
  }
  // Boiler produces steam; turbine and combustion engine make shaft power; generator energizes wires.
  for(int y=1;y<h-1;y++)for(int x=1;x<w-1;x++){
   final i=id(x,y),v=cells[i];power[i]=0;
   if(v==Mat.boiler){
    var heated=false;for(int dy=-1;dy<=1;dy++)for(int dx=-1;dx<=1;dx++){if(at(x+dx,y+dy)==Mat.fire||at(x+dx,y+dy)==Mat.lava)heated=true;}
    if(heated&&frame%3==0){for(final d in [const Offset(0,-1),const Offset(1,0),const Offset(-1,0)]){final nx=x+d.dx.toInt(),ny=y+d.dy.toInt();if(free(nx,ny)){put(nx,ny,Mat.steam);break;}}}
   }else if(v==Mat.turbine){
    var steam=false;for(int dy=-1;dy<=1;dy++)for(int dx=-1;dx<=1;dx++){if(at(x+dx,y+dy)==Mat.steam){cells[id(x+dx,y+dy)]=Mat.empty;steam=true;}}
    if(steam)power[i]=1;
   }else if(v==Mat.engine){
    var fuel=false,air=false;for(int dy=-1;dy<=1;dy++)for(int dx=-1;dx<=1;dx++){final n=at(x+dx,y+dy);if(n==Mat.gas){cells[id(x+dx,y+dy)]=Mat.smoke;fuel=true;}if(n==Mat.oxygen)air=true;}
    if(fuel&&air){power[i]=1;temp[i]=math.min(500,temp[i]+25).toDouble();if(rng.nextInt(3)==0&&free(x,y-1))put(x,y-1,Mat.smoke);}
   }else if(v==Mat.generator){
    var driven=false;for(int dy=-1;dy<=1;dy++)for(int dx=-1;dx<=1;dx++){final n=at(x+dx,y+dy);if((n==Mat.turbine||n==Mat.engine)&&power[id(x+dx,y+dy)]==1)driven=true;}
    if(driven&&frame%4==0){for(int dy=-1;dy<=1;dy++)for(int dx=-1;dx<=1;dx++){final nx=x+dx,ny=y+dy;if(at(nx,ny)==Mat.wire)power[id(nx,ny)]=1;}}
   }else if(v==Mat.battery){power[i]=1;}
  }
  // Powder, liquid and gas movement.
  for(int y=h-2;y>=1;y--)for(int n=0;n<w;n++){
   final x=frame.isEven?w-1-n:n,i=id(x,y),v=cells[i];if(v==Mat.empty||Mat.solids.contains(v))continue;
   if(Mat.gases.contains(v)){if(free(x,y-1)){cells[id(x,y-1)]=v;cells[i]=Mat.empty;}else{final d=rng.nextBool()?1:-1;if(free(x+d,y-1)){cells[id(x+d,y-1)]=v;cells[i]=Mat.empty;}}}
   else if([Mat.sand,Mat.ash,Mat.snow,Mat.salt,Mat.coal].contains(v)){if(free(x,y+1)){cells[id(x,y+1)]=v;cells[i]=Mat.empty;}else{final d=rng.nextBool()?1:-1;if(free(x+d,y+1)){cells[id(x+d,y+1)]=v;cells[i]=Mat.empty;}}}
   else if(Mat.liquids.contains(v)){if(free(x,y+1)){cells[id(x,y+1)]=v;cells[i]=Mat.empty;}else{final d=rng.nextBool()?1:-1;final nx=free(x+d,y)?x+d:(free(x-d,y)?x-d:x);if(nx!=x){cells[id(nx,y)]=v;cells[i]=Mat.empty;}}}
  }
 }
 void paint(Offset p,Size s){final x=(p.dx/(s.width/w)).floor(),y=(p.dy/(s.height/h)).floor();for(int dy=-brush;dy<=brush;dy++)for(int dx=-brush;dx<=brush;dx++){if(dx*dx+dy*dy>brush*brush+1||!inside(x+dx,y+dy))continue;final i=id(x+dx,y+dy);if(selected==Mat.empty){cells[i]=0;temp[i]=20;power[i]=0;}else if(cells[i]==0||Mat.solids.contains(selected)||selected==Mat.fire||selected==Mat.lava){cells[i]=selected;temp[i]=selected==Mat.fire?650:20;}}setState((){});}
 void clear()=>setState((){cells.fillRange(0,cells.length,0);temp.fillRange(0,temp.length,20);power.fillRange(0,power.length,0);});
 @override Widget build(BuildContext context){
  final groups=<String,List<int>>{'Порошки':[Mat.sand,Mat.ash,Mat.snow,Mat.salt,Mat.coal,Mat.dirt,Mat.grass],'Жидкости':[Mat.water,Mat.oil,Mat.gas,Mat.acid,Mat.lava,Mat.mud],'Газы и огонь':[Mat.fire,Mat.smoke,Mat.steam,Mat.oxygen,Mat.hydrogen,Mat.spark],'Материалы':[Mat.stone,Mat.wood,Mat.ice,Mat.iron,Mat.copper,Mat.gold,Mat.glass,Mat.steel,Mat.plastic,Mat.rubber,Mat.brick,Mat.obsidian],'Особые':[Mat.uranium,Mat.waste],'Механизмы':[Mat.pipe,Mat.wire,Mat.boiler,Mat.turbine,Mat.engine,Mat.generator,Mat.battery,Mat.fan]};
  return Scaffold(appBar:AppBar(title:const Text('SANDBOX: ENGINEERING',style:TextStyle(fontSize:15,fontWeight:FontWeight.w900,letterSpacing:1)),actions:[IconButton(onPressed:()=>setState(()=>paused=!paused),icon:Icon(paused?Icons.play_arrow:Icons.pause)),IconButton(onPressed:clear,icon:const Icon(Icons.delete_outline))]),body:SafeArea(child:Column(children:[
   Padding(padding:const EdgeInsets.symmetric(horizontal:14,vertical:5),child:Row(children:[Icon(Icons.circle,size:8,color:paused?Colors.orange:const Color(0xFF9BE36D)),const SizedBox(width:8),Text(paused?'ПАУЗА':'41 ЭЛЕМЕНТ • СИМУЛЯЦИЯ',style:const TextStyle(fontSize:10,letterSpacing:1,color:Color(0xFF9BA5B5),fontWeight:FontWeight.bold)),const Spacer(),Text('Кисть $brush',style:const TextStyle(fontSize:10,color:Colors.white54)),PopupMenuButton<int>(onSelected:(v)=>setState(()=>brush=v),itemBuilder:(_)=>[2,3,5,8].map((v)=>PopupMenuItem(value:v,child:Text('Размер $v'))).toList(),icon:const Icon(Icons.brush,size:18))])),
   Expanded(child:Padding(padding:const EdgeInsets.symmetric(horizontal:10),child:ClipRRect(borderRadius:BorderRadius.circular(12),child:LayoutBuilder(builder:(c,b)=>GestureDetector(behavior:HitTestBehavior.opaque,onPanStart:(d)=>paint(d.localPosition,b.biggest),onPanUpdate:(d)=>paint(d.localPosition,b.biggest),onTapDown:(d)=>paint(d.localPosition,b.biggest),child:CustomPaint(size:Size.infinite,painter:PixelPainter(cells,power,w,h))))))),
   const SizedBox(height:8),
   SizedBox(height:124,child:ListView(padding:const EdgeInsets.symmetric(horizontal:10),children:groups.entries.map((g)=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Padding(padding:const EdgeInsets.only(left:4,top:4,bottom:3),child:Text(g.key.toUpperCase(),style:const TextStyle(fontSize:9,color:Colors.white38,letterSpacing:1.2,fontWeight:FontWeight.bold))),SizedBox(height:42,child:ListView(scrollDirection:Axis.horizontal,children:g.value.map((v)=>Padding(padding:const EdgeInsets.only(right:5),child:Material(color:selected==v?const Color(0xFF35452D):const Color(0xFF1A202B),borderRadius:BorderRadius.circular(9),child:InkWell(borderRadius:BorderRadius.circular(9),onTap:()=>setState(()=>selected=v),child:Container(width:68,padding:const EdgeInsets.symmetric(horizontal:5,vertical:4),decoration:BoxDecoration(borderRadius:BorderRadius.circular(9),border:Border.all(color:selected==v?const Color(0xFF9BE36D):Colors.white10)),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[Container(width:12,height:12,decoration:BoxDecoration(color:Mat.colors[v],borderRadius:BorderRadius.circular(3))),const SizedBox(height:3),Text(Mat.names[v],maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(fontSize:8))])))))).toList()))])).toList())),
   Padding(padding:const EdgeInsets.only(bottom:6,top:3),child:Text('Выбери элемент и рисуй на поле • Машины требуют подачи ресурсов',style:TextStyle(fontSize:9,color:Colors.white.withValues(alpha:.38))))
  ])));
 }
}
class PixelPainter extends CustomPainter{
 PixelPainter(this.cells,this.power,this.w,this.h);
 final List<int> cells,power;final int w,h;
 @override void paint(Canvas canvas,Size size){canvas.drawColor(const Color(0xFF171D27),BlendMode.src);final p=Paint()..isAntiAlias=false;final cw=size.width/w,ch=size.height/h;
  for(int y=0;y<h;y++)for(int x=0;x<w;x++){final i=y*w+x,v=cells[i];if(v==Mat.empty)continue;final r=Rect.fromLTWH(x*cw,y*ch,cw+.3,ch+.3);p.color=Mat.colors[v];canvas.drawRect(r,p);
   if(v==Mat.fire||v==Mat.lava||v==Mat.uranium){p.color=Colors.white.withValues(alpha:v==Mat.fire?.22:.12);canvas.drawRect(Rect.fromLTWH(r.left+cw*.25,r.top+ch*.2,cw*.35,ch*.35),p);}
   if(Mat.machine(v)){p.color=const Color(0xFF263442);canvas.drawRect(Rect.fromLTWH(r.left+cw*.18,r.top+ch*.18,cw*.64,ch*.64),p);p.color=const Color(0xFFB9D2D9);canvas.drawRect(Rect.fromLTWH(r.left+cw*.35,r.top+ch*.35,cw*.3,ch*.3),p);if(power[i]==1){p.color=const Color(0xFF9BE36D);canvas.drawRect(Rect.fromLTWH(r.left+cw*.42,r.top+ch*.42,cw*.16,ch*.16),p);}}
  }
  p.color=const Color(0xFF242D39);p.strokeWidth=.35;for(int x=0;x<=w;x+=10)canvas.drawLine(Offset(x*cw,0),Offset(x*cw,size.height),p);for(int y=0;y<=h;y+=10)canvas.drawLine(Offset(0,y*ch),Offset(size.width,y*ch),p);
 }
 @override bool shouldRepaint(covariant PixelPainter old)=>true;
}
