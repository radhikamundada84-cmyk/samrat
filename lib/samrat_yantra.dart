import 'dart:math' as math;
import 'package:flutter/material.dart';

class SamratScreen extends StatefulWidget {
  const SamratScreen({super.key});

  @override
  _SamratScreenState createState() => _SamratScreenState();
}

class _SamratScreenState extends State<SamratScreen> {
  // Baseline Jaipur dimensions (reference)
  double H_ref = 27.43; // meters (Jaipur Samrat height)
  double latitude = 23.1765; // user location in degrees (example from screenshot)
  double scale = 1.0; // visual scale for drawing (not physical)
  // derived:
  double base = 0.0;
  double hyp = 0.0;
  double gnomonAngle = 0.0;

  @override
  void initState() {
    super.initState();
    _recalc();
  }

  void _recalc() {
    final phi = latitude * math.pi / 180.0;
    gnomonAngle = latitude;
    base = H_ref / math.tan(phi); // B = H / tan(phi)
    hyp = H_ref / math.sin(phi);  // Hyp = H / sin(phi)
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final labelStyle = const TextStyle(fontSize: 16, color: Colors.black87);
    return Scaffold(
      appBar: AppBar(title: const Text('Samrat Yantra — computed from Jaipur baseline')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Card(
              color: Colors.blue[100],
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    Row(children: [
                      Expanded(child: Text('Latitude', style: labelStyle)),
                      const SizedBox(width: 12),
                      SizedBox(
                        width: 140,
                        child: TextFormField(
                          initialValue: latitude.toString(),
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(border: OutlineInputBorder()),
                          onFieldSubmitted: (v) {
                            final parsed = double.tryParse(v);
                            if (parsed != null) {
                              latitude = parsed;
                              _recalc();
                            }
                          },
                        ),
                      ),
                    ]),
                    const SizedBox(height: 8),
                    Row(children: [
                      Expanded(child: Text('Jaipur baseline Height (m)', style: labelStyle)),
                      const SizedBox(width: 12),
                      SizedBox(width: 140, child: TextFormField(
                        initialValue: H_ref.toString(),
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(border: OutlineInputBorder()),
                        onFieldSubmitted: (v) {
                          final p = double.tryParse(v);
                          if (p != null) {
                            H_ref = p;
                            _recalc();
                          }
                        },
                      )),
                    ]),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        ElevatedButton(
                          onPressed: () { _recalc(); },
                          child: const Text('Compute Dimensions'),
                        ),
                        const SizedBox(width: 16),
                        Text('Scale (visual):', style: labelStyle),
                        Slider(value: scale, min: 0.2, max: 3.0, divisions: 28, onChanged: (v){ setState(()=>scale=v); })
                      ],
                    )
                  ],
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Canvas for 2D drawing
            Container(
              height: 360,
              color: Colors.white,
              padding: const EdgeInsets.all(8),
              child: CustomPaint(
                painter: SamratPainter(H_ref, base, hyp, gnomonAngle, scale),
                child: Container(),
              ),
            ),

            const SizedBox(height: 12),

            // Dimensions list
            Card(
              color: Colors.blue[50],
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Yantra Dimensions (using Jaipur baseline)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text('Height: ${H_ref.toStringAsFixed(2)} m'),
                    Text('Gnomon Angle: ${gnomonAngle.toStringAsFixed(2)}°'),
                    Text('Base Length: ${base.toStringAsFixed(2)} m'),
                    Text('Hypotenuse: ${hyp.toStringAsFixed(2)} m'),
                    const SizedBox(height: 8),
                    const Text('Note: sizes are Jaipur baseline; angles & projections computed for input latitude.'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SamratPainter extends CustomPainter {
  final double H;
  final double B;
  final double Hyp;
  final double angleDeg;
  final double visualScale;
  SamratPainter(this.H, this.B, this.Hyp, this.angleDeg, this.visualScale);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.stroke..strokeWidth = 2.0..color = Colors.blue.shade900;
    final center = Offset(size.width/2, size.height*0.8);

    // We'll draw a side cross-section: triangle with height H and base B.
    // Map physical meters -> pixels:
    // Choose pxPerMeter that fits both H and B in canvas
    final margin = 20.0;
    final maxMeters = math.max(H, B);
    final pxPerMeter = (size.width - 2*margin) / (maxMeters * 1.1) * visualScale;

    final ptTop = Offset(center.dx, center.dy - H*pxPerMeter); // top of gnomon
    final ptBaseLeft = Offset(center.dx - B*pxPerMeter/2, center.dy);
    final ptBaseRight = Offset(center.dx + B*pxPerMeter/2, center.dy);

    // base line
    canvas.drawLine(ptBaseLeft, ptBaseRight, paint);

    // gnomon (triangle hypotenuse line) from top to right base
    final hypPaint = Paint()..style = PaintingStyle.stroke..strokeWidth = 3..color = Colors.blue;
    canvas.drawLine(ptTop, ptBaseRight, hypPaint);

    // vertical height marker (dashed)
    final dashPaint = Paint()..style = PaintingStyle.stroke..strokeWidth = 1..color = Colors.grey;
    double dashY = ptTop.dy;
    while (dashY < ptBaseLeft.dy) {
      canvas.drawLine(Offset(ptTop.dx - 6, dashY), Offset(ptTop.dx + 6, dashY), dashPaint);
      dashY += 6;
    }

    // gnomon angle arrow (red)
    final red = Paint()..color = Colors.red..strokeWidth = 4;
    canvas.drawLine(ptTop, Offset(ptTop.dx, ptTop.dy + 20), red);

    // labels
    final textPainter = (String s, Offset p) {
      final tp = TextPainter(text: TextSpan(text: s, style: TextStyle(color: Colors.black, fontSize: 12)), textDirection: TextDirection.ltr);
      tp.layout();
      tp.paint(canvas, p);
    };

    textPainter('H = ${H.toStringAsFixed(2)} m', Offset(ptTop.dx + 6, ptTop.dy - 18));
    textPainter('Base = ${B.toStringAsFixed(2)} m', Offset(ptBaseRight.dx - 80, ptBaseRight.dy + 6));
    textPainter('Hyp = ${Hyp.toStringAsFixed(2)} m', Offset((ptTop.dx + ptBaseRight.dx)/2 + 6, (ptTop.dy + ptBaseRight.dy)/2 - 6));
    textPainter('Gnomon angle = ${angleDeg.toStringAsFixed(2)}°', Offset(ptTop.dx - 120, ptTop.dy + 24));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
