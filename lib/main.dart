import 'dart:async';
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
  String nombre = "MARIA ELIZABETH";
  // variable de apellido
  String apellido = "TACURI GUAMAN";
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
            padding: EdgeInsets.fromLTRB(10, 30, 10, 10),
            child: FlipCard(
              direction: FlipDirection.HORIZONTAL,
              front: _buildCard(isFront: true),
              back: _buildCard(isFront: false),
            ),
          ),

          // botón de la hamburguesa
          Positioned(
            top: 55,
            left: 25,
            child: GestureDetector(
              onTap: () => _scaffoldKey.currentState?.openDrawer(),
              child: Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.3),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.menu, size: 30, color: Colors.blue[900]),
              ),
            ),
          ),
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
        border: Border.all(color: Colors.blue.shade900, width: 2),
        // imagen de fondo
        image: DecorationImage(
          image: AssetImage('assets/background.png'),
          fit: BoxFit.cover,
          colorFilter: ColorFilter.mode(
            Colors.white.withOpacity(0.7),
            BlendMode.dstATop,
          ),
        ),
      ),
      // 3. EL STACK (Capas)
      child: ClipRRect(
        // se conecta con el de abajo
        // agregue este para asegurar que nada se salga de lo bordes
        borderRadius: BorderRadius.circular(18),
        child:
            // Capa 1: El contenido (Foto o QR)
            isFront ? _contenidoFrontal() : _contenidoTrasero(),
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
              begin: Alignment(-2.0 + _controller.value * 4, 0.0),
              end: Alignment(-1.0 + _controller.value * 4, 0.0),
              colors: [
                Colors.transparent,
                Colors.yellow.withOpacity(0.1), // El "destello"
                Colors.white.withOpacity(0.4),
                Colors.yellow.withOpacity(0.1),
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
            Image.asset('assets/UPS-logo.png', height: 55, fit: BoxFit.contain),
            SizedBox(height: 10),
            // palabras de carnet estudiantil
            Text(
              csEs,
              style: TextStyle(
                color: Colors.blue[900],
                fontWeight: FontWeight.bold,
                fontSize: 24,
              ),
            ),
          ],
        ),
        // // itulo superior(carnet estudiantil)
        // Text(csEs, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22)),

        // foto para la aplicación
        CircleAvatar(
          radius: 100,
          backgroundColor: Colors.blueGrey,
          backgroundImage: AssetImage('assets/avatar1.jpeg'),
        ), // Tu foto
        SizedBox(height: 10),

        // nombres del usuario
        Text(
          nombre,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
            height: -1.5,
          ),
        ),
        Text(
          apellido,
          style: TextStyle(
            fontWeight: FontWeight.normal,
            fontSize: 18,
            height: -0.3,
          ),
        ),

        // // CODIGO QR
        // Container(
        //   padding: EdgeInsets.all(10),
        //   decoration: BoxDecoration(
        //     color: Colors.white,
        //     borderRadius: BorderRadius.circular(10),
        //     border: Border.all(color: Colors.black12),
        //   ),
        //   child: QrImageView(
        //     data: qrCode,
        //     version: QrVersions.auto,
        //     size: 180.0,
        //   ),
        // ),
        // ClipRRect(
        //   borderRadius:  BorderRadius.circular(10),
        //   child: _efectoBrillo(),
        // ),
        // SizedBox(height: 40),

        // Stack(
        //   children: [
        //     Container(padding: EdgeInsets.all(10),
        //     decoration: BoxDecoration(color: Colors.white,
        //     borderRadius: BorderRadius.circular(10),
        //     border: Border.all(color: Colors.blue.shade900, width: 3),
        //     ),
        //     child: ShaderMask(shaderCallback: (Rect bounds){
        //       return LinearGradient(
        //         begin: Alignment.topLeft,
        //         end: Alignment.bottomRight,
        //         colors:[
        //           Colors.yellow.shade600,
        //           Colors.blue.shade900,
        //         ],
        //         stops: [0.3, 0.7],
        //       ).createShader(bounds);
        //     }),
        //     ),
        //     // Container(
        //     //   padding: EdgeInsets.all(10),
        //     //   decoration: BoxDecoration(
        //     //     color: Colors.white,
        //     //     borderRadius: BorderRadius.circular(10),
        //     //     border: Border.all(color: Colors.black12),
        //     //   ),

        //       child: QrImageView(
        //         data: qrCode,
        //         version: QrVersions.auto,
        //         size: 180.0,
        //         // colores base
        //         eyeStyle: QrEyeStyle(
        //           eyeShape: QrEyeShape.square,
        //           color: Colors.black,
        //         ),
        //         // fin de colores base
        //         //nose
        //         dataModuleStyle: QrDataModuleStyle(
        //           dataModuleShape: QrDataModuleShape.square,
        //           color: Colors.black,
        //           // nose
        //         ),
        //       ),
        //     ),
        //     // Brillo encima del QR
        //     Positioned.fill(
        //       child: ClipRRect(
        //         borderRadius: BorderRadius.circular(10),
        //         child: _efectoBrillo(),
        //       ),
        //     ),
        //   ],
        // ),
        // SizedBox(height: 40),
        // ...existing code...
        // Stack(
        //   children: [
        //     Container(
        //       padding: EdgeInsets.all(10),
        //       decoration: BoxDecoration(
        //         color: Colors.white,
        //         borderRadius: BorderRadius.circular(10),
        //         border: Border.all(color: Colors.blue.shade900, width: 3),
        //       ),
        //       child: ShaderMask(
        //         blendMode: BlendMode.srcIn,
        //         shaderCallback: (Rect bounds) {
        //           return LinearGradient(
        //             begin: Alignment.topLeft,
        //             end: Alignment.bottomRight,
        //             colors: [
        //               Colors.yellow.shade600,
        //               Colors.blue.shade900,
        //             ],
        //             stops: [0.3, 0.7],
        //           ).createShader(bounds);
        //         },
        //         child: QrImageView(
        //           data: qrCode,
        //           version: QrVersions.auto,
        //           size: 230.0,
        //           eyeStyle: QrEyeStyle(
        //             eyeShape: QrEyeShape.square,
        //             color: Colors.white,
        //           ),
        //           dataModuleStyle: QrDataModuleStyle(
        //             dataModuleShape: QrDataModuleShape.square,
        //             color: Colors.white,
        //           ),
        //         ),
        //       ),
        //     ),
        //     Positioned.fill(
        //       child: ClipRRect(
        //         borderRadius: BorderRadius.circular(10),
        //         child: _efectoBrillo(),
        //       ),
        //     ),
        //   ],
        // ),
        // SizedBox(height: 40),
        // // ...existing code...
        // Container(
        //   // 1. EL CONTENEDOR BLANCO CON BORDE AZUL
        //   padding: EdgeInsets.all(15), // Un poco más de espacio interno
        //   decoration: BoxDecoration(
        //     color: Colors.white,
        //     borderRadius: BorderRadius.circular(20), // Bordes más redondeados como la imagen
        //     border: Border.all(color: Colors.blue.shade900, width: 3),
        //     boxShadow: [
        //       BoxShadow(
        //         color: Colors.black12,
        //         blurRadius: 10,
        //         offset: Offset(0, 5),
        //       )
        //     ],
        //   ),
        //   child: Stack(
        //     children: [
        //       // 2. EL GRADIENTE APLICADO AL QR
        //       ShaderMask(
        //         blendMode: BlendMode.srcIn, // Esto "pinta" el gradiente solo donde hay puntos negros
        //         shaderCallback: (Rect bounds) {
        //           return LinearGradient(
        //             // Ajustamos la dirección para que sea más horizontal (izquierda a derecha)
        //             begin: Alignment.centerLeft,
        //             end: Alignment.centerRight,
        //             colors: [
        //               Color(0xFFD4AF37), // Un dorado más preciso
        //               Colors.blue.shade900, // Azul oscuro
        //             ],
        //             // Ajustamos los stops para que el dorado no se coma todo el QR
        //             stops: [0.1, 0.6],
        //           ).createShader(bounds);
        //         },
        //         child: QrImageView(
        //           data: qrCode,
        //           version: 8,
        //           size: 200.0,
        //           gapless: false, // Importante: false ayuda a que se vean los puntos separados

        //           // 3. LA CLAVE: CAMBIAR A CÍRCULOS
        //           dataModuleStyle: QrDataModuleStyle(
        //             dataModuleShape: QrDataModuleShape.square, // Esto crea el efecto de puntos
        //             color: Colors.black, // Color base (el ShaderMask lo reemplazará)
        //           ),

        //           eyeStyle: QrEyeStyle(
        //             eyeShape: QrEyeShape.square, // Mantenemos cuadrado para las esquinas
        //             color: Colors.black, // Color base
        //           ),
        //         ),
        //       ),

        //       // 4. EL EFECTO DE BRILLO (Tu código original, ajustado al tamaño)
        //       Positioned.fill(
        //         // child: ClipRRect(
        //         //   borderRadius: BorderRadius.circular(10),
        //           child: _efectoBrillo(),
        //         ),
        //       // ),
        //     ],
        //   ),
        // ),
        // ...existing code...
        SizedBox(
          width: 240,
          height: 240, // tamaño fijo para que el Stack tenga espacio
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.blue.shade900, width: 3),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 10,
                  offset: Offset(0, 5),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: QrImageView(
                      data: qrCode,
                      version: 8,
                      gapless: false,
                      dataModuleStyle: QrDataModuleStyle(
                        dataModuleShape: QrDataModuleShape.square,
                        color: Colors.blue.shade900,
                      ),
                      eyeStyle: QrEyeStyle(
                        eyeShape: QrEyeShape.square,
                        color: Colors.blue.shade900,
                      ),
                    ),
                  ),
                  Positioned.fill(child: _efectoBrillo()),
                ],
              ),
            ),
          ),
        ),
        // ...existing code...

        // codigo para la imagen inferior
        Align(
          alignment: Alignment.bottomLeft,
          child: Padding(
            padding: EdgeInsets.only(left: 10, bottom: 10),
            child: Image.asset('assets/SALESIANOS-logo.png', width: 50),
          ),
        ),
        // final del codigo de la imagen inferior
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

  // // ===== cara trasera =============
  // Widget _contenidoTrasero() {
  //   return Column(
  //     mainAxisAlignment: MainAxisAlignment.spaceEvenly,
  //     children: [
  //       Column(
  //         children: [
  //           Image.asset('assets/UPS-logo.png', height: 60, fit: BoxFit.contain),
  //           SizedBox(height: 10),
  //           Text(
  //             csEs,
  //             style: TextStyle(
  //               color: Colors.blue[900],
  //               fontWeight: FontWeight.bold,
  //               fontSize: 24,
  //             ),
  //           ),
  //           // foto para la aplicación
  //           CircleAvatar(
  //             radius: 100,
  //             backgroundColor: Colors.blueGrey,
  //             backgroundImage: AssetImage('assets/avatar1.jpeg'),
  //           ), // Tu foto
  //           SizedBox(height: 10),

  //           // nombres del usuario
  //           Text(
  //             nombre,
  //             style: TextStyle(
  //               fontWeight: FontWeight.bold,
  //               fontSize: 20,
  //               height: -1.5,
  //             ),
  //           ),
  //           Text(
  //             apellido,
  //             style: TextStyle(
  //               fontWeight: FontWeight.normal,
  //               fontSize: 18,
  //               height: -0.3,
  //             ),
  //           ),
  //           // creación linea amarilla divisora
  //           Divider(
  //             color: Colors.yellow[700]!.withOpacity(0.4),
  //             thickness: 3,
  //             indent: 20,
  //             endIndent: 20,
  //           ),

  //           // codigo para la imagen inferior
  //           Align(
  //             alignment: Alignment.bottomLeft,
  //             child: Padding(
  //               padding: EdgeInsets.only(left: 10, bottom: 10),
  //               child: Image.asset('assets/SALESIANOS-logo.png', width: 50),
  //             ),
  //           ),

  //           // final del codigo de la imagen inferior
  //         ],
  //       ),
  //     ],
  //   );
  // }
  // ===== cara trasera =============
  Widget _contenidoTrasero() {
    return Column(
      // 1. ALINEACIÓN PRINCIPAL (Igual que el frente)
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        
        // --- BLOQUE 1: ENCABEZADO ---
        Column(
          children: [
            Image.asset('assets/UPS-logo.png', height: 60, fit: BoxFit.contain),
            SizedBox(height: 10),
            Text(
              csEs,
              style: TextStyle(
                color: Colors.blue[900],
                fontWeight: FontWeight.bold,
                fontSize: 24,
              ),
            ),
          ],
        ),

        // --- BLOQUE 2: FOTO ---
        CircleAvatar(
          radius: 100,
          backgroundColor: Colors.blueGrey,
          backgroundImage: AssetImage('assets/avatar1.jpeg'),
        ),

        // --- BLOQUE 3: NOMBRE ---
        Column(
          children: [
             Text(
              nombre,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, height: 1.0),
            ),
            Text(
              apellido,
              style: TextStyle(fontWeight: FontWeight.normal, fontSize: 18, height: 1.0),
            ),
          ],
        ),

        // --- BLOQUE 4: DATOS ACADÉMICOS (Reemplaza al QR) ---
        // IMPORTANTE: Le damos una altura fija similar al QR del frente (aprox 200-230)
        // para que la distribución vertical no cambie al girar.
        Container(
          height: 230, 
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 20), // Margen a los lados
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, // Alineado a la izquierda
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // La línea amarilla
              Divider(
                color: Colors.yellow[700]!.withOpacity(0.8),
                thickness: 3,
                endIndent: 20, // Que no llegue hasta el final
              ),
              SizedBox(height: 10),
              
              // CARRERA
              Text(
                "CARRERA DE COMPUTACIÓN",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black87),
              ),
              SizedBox(height: 8),

              // EMAIL (Uso RichText para combinar estilos Azul/Negro)
              _infoText("Email:", "ttacuri@est.ups.edu.ec"),
              
              // C.I.
              _infoText("C.I.:", "0301241120"),
              
              // CAMPUS
              _infoText("CAMPUS:", "El Vecino"),
            ],
          ),
        ),

        // --- BLOQUE 5: LOGO INFERIOR ---
        Align(
          alignment: Alignment.bottomLeft,
          child: Padding(
            padding: EdgeInsets.only(left: 10, bottom: 10),
            child: Image.asset('assets/SALESIANOS-logo.png', width: 50),
          ),
        ),
      ],
    );
  }

  // Pequeña función auxiliar para no repetir código en los textos (Email, CI, Campus)
  Widget _infoText(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4.0),
      child: RichText(
        text: TextSpan(
          style: TextStyle(fontSize: 15, color: Colors.black87, fontFamily: 'Arial'), // Fuente base
          children: [
            TextSpan(
              text: "$label ", 
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue[900])
            ),
            TextSpan(text: value),
          ],
        ),
      ),
    );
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
