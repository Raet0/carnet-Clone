import 'dart:ffi';

import 'package:flutter/material.dart';
import 'package:flip_card/flip_card.dart'; // Para el giro
import 'package:qr_flutter/qr_flutter.dart'; // Para el QR
import 'dart:math'; // Para generar el número random

import 'package:image_picker/image_picker.dart';
import 'dart:io';

void main() => runApp(MaterialApp(home: CarnetDigital()));

class CarnetDigital extends StatefulWidget {
  @override
  _CarnetDigitalState createState() => _CarnetDigitalState();
}

class _CarnetDigitalState extends State<CarnetDigital>
    with SingleTickerProviderStateMixin {
  // 1. VARIABLES DE ESTADO

  // variable de nombre
  String nombre = "PATRICIO RAFAEL";
  // variable de apellido
  String apellido = "PRIETO SIGUENZA";
  // variable de carnet estudiantil
  String csEs = "Carnet Estudiantil";
  // variable para la hambuerguesa drawer
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  String qrCode = Random().nextInt(999999).toString();
  late AnimationController _controller; // Controla el tiempo del brillo

  @override
  void initState() {
    super.initState();
    // Configuramos el brillo para que dure 3 segundos y se repita siempre
    _controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: 3),
    )..repeat();
  }

  @override
  Widget build(BuildContext context) {

    // voy a crear una variable para obtener el tamaño real de un dispositivo
    final dispositivo_size = MediaQuery.of(context).size;

    return Scaffold(
      // conentando la variable de la hamburguesa
      key: _scaffoldKey,
    
      // implementación del tamaño completo de pantalla telefono
      body: Stack(
        children: [
          Container(
            width: dispositivo_size.width,
            height: dispositivo_size.height,
            padding: EdgeInsets.fromLTRB(10,30,10,10),
            child: FlipCard(
              direction: FlipDirection.HORIZONTAL,
            front: _buildCard(isFront: true), 
            back: _buildCard(isFront: false),
            ),
          ),

          // botón de la hamburguesa
          Positioned(
            top:55,
            left:25,
            child: GestureDetector(
              onTap: () => _scaffoldKey.currentState?.openDrawer(),
              child: Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.3),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.menu, size:30, color: Colors.blue[900]),
              )
            )
          )
        ],
      ),


      // creación del menu lateral opciones
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            DrawerHeader(
              decoration: BoxDecoration(
                color: Colors.blue[800],
                image: DecorationImage(
                  image: AssetImage("assets/fondo.jpg"),
                  fit: BoxFit.cover,
                  colorFilter: ColorFilter.mode(
                    Colors.black.withOpacity(0.4),
                    BlendMode.darken,
                  ),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    'Menú',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: Icon(Icons.settings),
              title: Text('Configuración', style: TextStyle(fontSize: 16)),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ConfiguracionScreen(),
                  ),
                );
              },
            ),
          ],
        ),
      ),

      // color fondo de la aplicación
      backgroundColor: Colors.white,

      // fin color fondo aplicación

      // // hamburguesa esquina superior izquierda
      // body: Stack(
      //   children: [

      //     // se tiene que juntar tanto el drawer como la función de giro

      //     // Center(child: _contenidoFrontal()),

      //     Center(

      //       // 2. EL WIDGET DE GIRO

      //       child: FlipCard(
      //         front: _buildCard(isFront: true),
      //         back: _buildCard(isFront: false),
      //       ),
      //     ),
      //     Positioned(
      //       top: 50,
      //       left: 20,
      //       child: Container(
      //         decoration: BoxDecoration(
      //           color: Colors.white.withOpacity(0.2),
      //           shape: BoxShape.circle,
      //         ),
      //         child: IconButton(
      //           icon: Icon(Icons.menu, size: 30, color: Colors.blue[900]),
      //           onPressed: () {
      //             _scaffoldKey.currentState?.openDrawer();
      //           },
      //         ),
      //       ),
      //     ),
      //   ],
      // ),
    );
  }

  Widget _buildCard({required bool isFront}) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10)],
        border: Border.all(color:Colors.blue.shade900,width: 2),
      ),
      // 3. EL STACK (Capas)
      child: ClipRRect( // se conecta con el de abajo
        // agregue este para asegurar que nada se salga de lo bordes
      borderRadius: BorderRadius.circular(18),
      child: Stack(
        children: [
          // Capa 1: El contenido (Foto o QR)
          isFront ? _contenidoFrontal() : _contenidoTrasero(),

          // Capa 2: El brillo animado
          _efectoBrillo(),
        ],
      ),
      )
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

  //          ====== cara principal =======

  Widget _contenidoFrontal() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [

        // foto de la unidad educativa
        // encabeado
        Column(
          children: [
            Image.asset('assets/UPS-logo.png',
            height: 60,
            fit: BoxFit.contain,
            ),
            SizedBox(height: 10),
            // palabras de carnet estudiantil
            Text(csEs,
            style: TextStyle(
              color : Colors.blue[900],
              fontWeight: FontWeight.bold,
              fontSize: 24
            )
            ),

          ],
        ),
        // // itulo superior(carnet estudiantil)
        // Text(csEs, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22)),

        // foto para la aplicación
        CircleAvatar(radius: 80, backgroundColor: Colors.blueGrey), // Tu foto
        SizedBox(height: 40),

        // nombres del usuario
        Text(
          nombre,
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        Text(
          apellido,
          style: TextStyle(fontWeight: FontWeight.normal, fontSize: 18),
        ),

        // CODIGO QR
        Container(
          padding: EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.black12),
          ),
          child: QrImageView(
            data: qrCode,
            version: QrVersions.auto,
            size: 180.0,
          ),
        ),
      ],
    );
  }
  // tengo error al querer implementar un función de extracción de la imagen entonces la voy a poner aca afuera;

  // generar persistencia de la imagen
  File? _image;
  Future<void> _pickImage(ImageSource source) async {
    final ImagePicker picker = ImagePicker();
    final XFile? selectedImage = await picker.pickImage(source: source);
    if (selectedImage != null) {
      setState(() {
        _image = File(selectedImage.path);
      });
    }
  }

  Widget _contenidoTrasero() {
    return Center(child: QrImageView(data: qrCode, size: 200));
  }

  @override
  void dispose() {
    _controller.dispose(); // Limpiamos la memoria al cerrar
    super.dispose();
  }
}

//  tuve que definirlo al final porque al parecer estaba dentro de una clase
// creación del la clase CONFIGURATION-SCREEN
class ConfiguracionScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Configuración')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Aqui iria el formulario para:'),
            SizedBox(height: 10),
            Text('cambiar el nombre del usuario'),
            Text('cambiar la foto del usuario'),
          ],
        ),
      ),
    );
  }
}
