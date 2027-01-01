import SwiftUI

extension Color {
    init(hex:Int) {
        self.init(.sRGB, red:Double((hex>>16)&255)/255,green:Double((hex>>8)&255)/255,blue:Double(hex&255)/255,opacity:1)
    }
    static let mintPad=Color(hex:0x57e3c6)
    static let skyPad=Color(hex:0x79bdff)
    static let amberPad=Color(hex:0xffc16f)
    static let dimPad=Color(hex:0x98aabc)
    static let inkPad=Color(hex:0x0b1520)
    static let edgePad=Color.white.opacity(0.085)
}
struct Knob: View {
    let tint:Color
    let selected:Bool
    var body:some View {
        ZStack {
            Circle().fill(LinearGradient(colors:[Color(hex:0x677689),Color(hex:0x101721)],startPoint:.top,endPoint:.bottom))
                .shadow(color:.black.opacity(0.85),radius:10,y:8)
            Circle().fill(LinearGradient(colors:[Color(hex:0x3b4859),Color(hex:0x202c3c)],startPoint:.top,endPoint:.bottom))
                .padding(1.8)
            Circle().stroke(tint.opacity(selected ? 1:0.72),lineWidth:1.7).padding(9)
                .shadow(color:tint.opacity(0.65),radius:4)
            Circle().fill(RadialGradient(colors:[Color(hex:0x39475a),Color(hex:0x212c39)],center:.topLeading,startRadius:12,endRadius:85)).padding(13)
            VStack(spacing:6) {
                ForEach(0..<3,id:\.self) { _ in
                    HStack(spacing:6) {
                        ForEach(0..<3,id:\.self) { _ in
                            Circle().fill(.black.opacity(0.57)).frame(width:5,height:5)
                                .shadow(color:.white.opacity(0.3),radius:0,y:1)
                        }
                    }
                }
            }
        }.frame(width:102,height:102)
    }
}
struct Dial:View {
    @ObservedObject var model:PanelModel
    let tint:Color
    @GestureState private var dragging = false
    private var selected:Direction? {
        if let v=model.dialVector {return Direction.hit(v.x,v.y,radius:1.0001)}
        return nil
    }
    private var offset:CGSize {
        if let v=model.dialVector {return CGSize(width:v.x*51,height:v.y*51)}
        return .zero
    }
    private var ticks:some View {
        Canvas { c, size in
            let r=size.width/2
            for i in 0..<72 {
                let a=Double(i)*(.pi/36)
                let big=i%6==0
                let medium=i%3==0
                let len:Double=big ? 10:(medium ? 7:3)
                let color=i%18==0 ? tint : Color.dimPad.opacity(big ? 0.65:0.35)
                var p=Path()
                p.move(to:CGPoint(x:r+(r-5)*cos(a),y:r+(r-5)*sin(a)))
                p.addLine(to:CGPoint(x:r+(r-5-len)*cos(a),y:r+(r-5-len)*sin(a)))
                c.stroke(p,with:.color(color),style:StrokeStyle(lineWidth:big ? 2:1,lineCap:.round))
            }
        }
    }
    private func direction(_ d:Direction)->some View {
        let on=selected==d
        let sub:String
        switch d {case .rear:sub="Y−";case .right:sub="X+";case .front:sub="Y+";case .left:sub="X−"}
        return VStack(spacing:3){
            Image(systemName:d.symbol).font(.system(size:20,weight:.bold))
            Text(sub).font(.system(size:10,weight:.bold,design:.monospaced))
        }
        .foregroundStyle(on ? Color.inkPad : tint)
        .frame(width:54,height:51)
        .background(Circle().fill(on ? tint:Color.clear))
        .offset(x:CGFloat(d.delta.0*92),y:CGFloat(d.delta.1*92))
    }
    var body:some View {
        ZStack {
            Circle().fill(Color(hex:0x0d141e)).shadow(color:.black.opacity(0.32),radius:6,y:5)
            Circle().stroke(Color.edgePad,lineWidth:1)
            ticks
            Circle().stroke(Color.white.opacity(0.10),lineWidth:1).padding(20)
            Circle().fill(RadialGradient(colors:[Color(hex:0x344353),Color(hex:0x141f2d),Color(hex:0x202d3a)],center:.center,startRadius:8,endRadius:124)).padding(21)
            Circle().fill(Color.black.opacity(0.28)).padding(78)
            Circle().stroke(.white.opacity(0.06),lineWidth:1).padding(77)
            ForEach(Direction.allCases,id:\.self) {d in direction(d)}
            Knob(tint:tint,selected:selected != nil || model.dialVector != nil).offset(offset)
                .animation(.interactiveSpring(response:0.19,dampingFraction:0.76),value:offset)
        }
        .frame(width:288,height:288)

        .contentShape(Circle())
        .gesture(DragGesture(minimumDistance: 0, coordinateSpace: .local)
            .updating($dragging) { _, state, _ in state = true }
            .onChanged { v in
                model.drag(x: v.location.x - 144, y: v.location.y - 144)
            }
            .onEnded { _ in model.release(.dial) })
        .onChange(of: dragging) { _, active in
            if !active { model.release(.dial) }
        }
        .accessibilityLabel("虚拟摇杆")
        .help("轻点箭头单步。按住或拖动可连续移动，离圆心越远速度越高。")
    }
}
