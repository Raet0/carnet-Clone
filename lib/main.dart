import 'package:flutter/material.dart';
import 'package:flip_card/flip_card.dart'; // Para el giro
import 'package:qr_flutter/qr_flutter.dart'; // Para el QR
import 'dart:math'; // Para generar el número random

void main() => runApp(MaterialApp(home: CarnetDigital()));

class CarnetDigital extends StatefulWidget {
  @override
  _CarnetDigitalState createState() => _CarnetDigitalState();
}

class _CarnetDigitalState extends State<CarnetDigital> with SingleTickerProviderStateMixin {
  // 1. VARIABLES DE ESTADO

  // variable de nombre
  String nombre = "PATRICIO RAFAEL";
  // variable de apellido
  String apellido = "PRIETO SIGUENZA";
  // variable de carnet estudiantil
  String csEs = "Carnet Estudiantil";

  String qrCode = Random().nextInt(999999).toString();
  late AnimationController _controller; // Controla el tiempo del brillo

  @override
  void initState() {
    super.initState();
    // Configuramos el brillo para que dure 3 segundos y se repita siempre
    _controller = AnimationController(
      vsync: this, 
      duration: Duration(seconds: 3)
    )..repeat();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        // 2. EL WIDGET DE GIRO
        child: FlipCard(
          front: _buildCard(isFront: true),
          back: _buildCard(isFront: false),
        ),
      ),
    );
  }

  Widget _buildCard({required bool isFront}) {
    return Container(
      width: 300, height: 500,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10)],
      ),
      // 3. EL STACK (Capas)
      child: Stack(
        children: [
          // Capa 1: El contenido (Foto o QR)
          isFront ? _contenidoFrontal() : _contenidoTrasero(),
          
          // Capa 2: El brillo animado
          _efectoBrillo(),
        ],
      ),
    );
  }

  Widget _efectoBrillo() {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              // Aquí la magia: la posición depende del valor del controlador
              begin: Alignment(-2.0 + _controller.value * 4, -1.0),
              end: Alignment(-1.0 + _controller.value * 4, 1.0),
              colors: [
                Colors.transparent,
                Colors.white.withOpacity(0.3), // El "destello"
                Colors.transparent,
              ],
            ),
          ),
        );
      },
    );
  }
  // centrando el texo
  

  Widget _contenidoFrontal() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // itulo superior(carnet estudiantil)
        Text(csEs, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22)),

        CircleAvatar(radius: 80, backgroundColor: Colors.blueGrey), // Tu foto
        SizedBox(height: 20),
        Text(nombre, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
        Text(apellido, style: TextStyle(fontWeight: FontWeight.normal, fontSize: 18)),

        // CODIGO QR
        Container(
          padding: EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.black12),
          ),
          child: QrImageView(data: qrCode,
          version: QrVersions.auto,
          size:180.0,)
        )
      ],
    );
  }

  Widget _contenidoTrasero() {
    return Center(
      child: QrImageView(data: qrCode, size: 200),
    );
  }

  @override
  void dispose() {
    _controller.dispose(); // Limpiamos la memoria al cerrar
    super.dispose();
  }
}