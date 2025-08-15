import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:flutter_cube/flutter_cube.dart' as cube;
import 'package:vector_math/vector_math_64.dart' as vm;

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dome Designer',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: DomeDesigner(),
    );
  }
}

class DomeDesigner extends StatefulWidget {
  @override
  _DomeDesignerState createState() => _DomeDesignerState();
}

class _DomeDesignerState extends State<DomeDesigner> {
  String facilityType = 'Tennis Court';
  int numberOfCourts = 1;
  double size = 30.0; // in meters
  List<String> features = [];
  Color domeColor = Colors.white;
  cube.Object? domeObject;
  List<cube.Object> courtObjects = [];
  List<cube.Object> featureObjects = [];
  List<cube.Object> doorObjects = [];
  cube.Scene? _scene;

  // Enhanced dome mesh with texture simulation
  cube.Mesh createDomeMesh(Color color, double radius) {
    const int segments = 32;
    final List<vm.Vector3> vertices = [];
    final List<cube.Polygon> indices = [];
    final List<Color> colors = [];

    for (int i = 0; i <= segments / 2; i++) {
      final double v = i / (segments / 2);
      final double phi = v * math.pi / 2;
      for (int j = 0; j <= segments; j++) {
        final double u = j / segments;
        final double theta = u * math.pi * 2;
        final double x = math.cos(theta) * math.sin(phi);
        final double y = math.cos(phi);
        final double z = math.sin(theta) * math.sin(phi);
        vertices.add(vm.Vector3(x * radius, y * radius, z * radius));
        // Simulate texture with gradient
        colors.add(Color.lerp(color, Colors.grey, (i / (segments / 2))) ?? color);
      }
    }

    for (int i = 0; i < segments / 2; i++) {
      for (int j = 0; j < segments; j++) {
        final int first = (i * (segments + 1)) + j;
        final int second = first + segments + 1;
        indices.add(cube.Polygon(first, second, first + 1));
        indices.add(cube.Polygon(second, second + 1, first + 1));
      }
    }

    final int centerIndex = vertices.length;
    vertices.add(vm.Vector3(0, 0, 0));
    colors.add(color.withOpacity(0.3));
    for (int i = 0; i <= segments; i++) {
      final double angle = i * math.pi * 2 / segments;
      vertices.add(vm.Vector3(math.cos(angle) * radius, 0, math.sin(angle) * radius));
      colors.add(color.withOpacity(0.3));
      if (i > 0) {
        indices.add(cube.Polygon(centerIndex, centerIndex + i, centerIndex + i + 1));
      }
    }

    return cube.Mesh(
      vertices: vertices,
      indices: indices,
      colors: colors,
    );
  }

  cube.Mesh createCourtMesh(double width, double length, Color color) {
    final vertices = [
      vm.Vector3(-width/2, 0, -length/2),
      vm.Vector3(width/2, 0, -length/2),
      vm.Vector3(width/2, 0, length/2),
      vm.Vector3(-width/2, 0, length/2),
    ];
    final indices = [
      cube.Polygon(0, 1, 2),
      cube.Polygon(0, 2, 3),
    ];
    return cube.Mesh(
      vertices: vertices,
      indices: indices,
      colors: List.filled(4, color),
    );
  }

  cube.Mesh createLightMesh() {
    final vertices = [
      vm.Vector3(-0.5, 0, -0.5),
      vm.Vector3(0.5, 0, -0.5),
      vm.Vector3(0.5, 2.0, -0.5),
      vm.Vector3(-0.5, 2.0, -0.5),
      vm.Vector3(-0.5, 0, 0.5),
      vm.Vector3(0.5, 0, 0.5),
      vm.Vector3(0.5, 2.0, 0.5),
      vm.Vector3(-0.5, 2.0, 0.5),
    ];
    final indices = [
      cube.Polygon(0, 1, 2), cube.Polygon(0, 2, 3),
      cube.Polygon(4, 6, 5), cube.Polygon(4, 7, 6),
      cube.Polygon(4, 5, 1), cube.Polygon(4, 1, 0),
      cube.Polygon(3, 2, 6), cube.Polygon(3, 6, 7),
      cube.Polygon(1, 5, 6), cube.Polygon(1, 6, 2),
      cube.Polygon(4, 0, 3), cube.Polygon(4, 3, 7),
    ];
    return cube.Mesh(
      vertices: vertices,
      indices: indices,
      colors: List.filled(8, Colors.yellow),
    );
  }

  cube.Mesh createVentMesh() {
    final vertices = [
      vm.Vector3(-1.0, 0, -1.0),
      vm.Vector3(1.0, 0, -1.0),
      vm.Vector3(1.0, 0.5, -1.0),
      vm.Vector3(-1.0, 0.5, -1.0),
      vm.Vector3(-1.0, 0, 1.0),
      vm.Vector3(1.0, 0, 1.0),
      vm.Vector3(1.0, 0.5, 1.0),
      vm.Vector3(-1.0, 0.5, 1.0),
    ];
    final indices = [
      cube.Polygon(0, 1, 2), cube.Polygon(0, 2, 3),
      cube.Polygon(4, 6, 5), cube.Polygon(4, 7, 6),
      cube.Polygon(4, 5, 1), cube.Polygon(4, 1, 0),
      cube.Polygon(3, 2, 6), cube.Polygon(3, 6, 7),
      cube.Polygon(1, 5, 6), cube.Polygon(1, 6, 2),
      cube.Polygon(4, 0, 3), cube.Polygon(4, 3, 7),
    ];
    return cube.Mesh(
      vertices: vertices,
      indices: indices,
      colors: List.filled(8, Colors.red),
    );
  }

  cube.Mesh createDoorMesh() {
    final vertices = [
      vm.Vector3(-1.0, 0, 0),
      vm.Vector3(1.0, 0, 0),
      vm.Vector3(1.0, 3.0, 0),
      vm.Vector3(-1.0, 3.0, 0),
      vm.Vector3(-1.0, 0, -0.1),
      vm.Vector3(1.0, 0, -0.1),
      vm.Vector3(1.0, 3.0, -0.1),
      vm.Vector3(-1.0, 3.0, -0.1),
    ];
    final indices = [
      cube.Polygon(0, 1, 2), cube.Polygon(0, 2, 3),
      cube.Polygon(4, 5, 6), cube.Polygon(4, 6, 7),
      cube.Polygon(0, 4, 5), cube.Polygon(0, 5, 1),
      cube.Polygon(1, 5, 6), cube.Polygon(1, 6, 2),
      cube.Polygon(2, 6, 7), cube.Polygon(2, 7, 3),
      cube.Polygon(3, 7, 4), cube.Polygon(3, 4, 0),
    ];
    return cube.Mesh(
      vertices: vertices,
      indices: indices,
      colors: List.filled(8, Colors.grey),
    );
  }

  void _updateModel() {
    if (_scene == null) return;

    final double domeRadius = size / 2;

    // Create dome
    domeObject = cube.Object(
      name: 'dome',
      position: vm.Vector3(0, 0, 0),
      mesh: createDomeMesh(domeColor, domeRadius),
    );

    // Create courts
    courtObjects.clear();
    final double courtWidth = (size * 0.8) / numberOfCourts;
    final double courtLength = size * 0.8;
    final double courtSpacing = size * 0.05;
    for (int i = 0; i < numberOfCourts; i++) {
      final courtColor = facilityType == 'Tennis Court'
          ? Colors.green
          : Colors.blue.shade200;
      final court = cube.Object(
        name: 'court$i',
        position: vm.Vector3(
          -size / 2 + courtSpacing + (courtWidth * i) + (courtSpacing * i) + (courtWidth / 2),
          0.01,
          0,
        ),
        mesh: createCourtMesh(courtWidth, courtLength, courtColor),
      );
      courtObjects.add(court);
    }

    // Create features
    featureObjects.clear();
    if (features.contains('Lights')) {
      for (int i = 0; i < 4; i++) {
        final angle = math.pi / 2 * i;
        final light = cube.Object(
          name: 'light$i',
          position: vm.Vector3(
            domeRadius * 0.8 * math.cos(angle),
            0.5,
            domeRadius * 0.8 * math.sin(angle),
          ),
          mesh: createLightMesh(),
        );
        featureObjects.add(light);
      }
    }
    if (features.contains('Flooring')) {
      final flooring = cube.Object(
        name: 'flooring',
        position: vm.Vector3(0, 0.02, 0),
        mesh: createCourtMesh(size * 0.9, size * 0.9, Colors.blue.shade700),
      );
      featureObjects.add(flooring);
    }
    if (features.contains('Heating') || features.contains('Cooling')) {
      final vent = cube.Object(
        name: 'vent',
        position: vm.Vector3(0, 0.1, 0),
        mesh: createVentMesh(),
      );
      featureObjects.add(vent);
    }

    // Create doors
    doorObjects.clear();
    if (features.contains('Doors')) {
      final int doorCount = 2;
      for (int i = 0; i < doorCount; i++) {
        final angle = (math.pi * 2 / doorCount) * i - math.pi / 2;
        final door = cube.Object(
          name: 'door$i',
          position: vm.Vector3(
            domeRadius * math.cos(angle),
            0,
            domeRadius * math.sin(angle),
          ),
          rotation: vm.Vector3(0, angle * 180 / math.pi, 0),
          mesh: createDoorMesh(),
        );
        doorObjects.add(door);
      }
    }

    // Update the scene
    _scene!.world.children = [
      if (domeObject != null) domeObject!,
      ...courtObjects,
      ...featureObjects,
      ...doorObjects,
    ];
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Dome Designer')),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Column(
                children: [
                  Container(
                    width: constraints.maxWidth,
                    height: constraints.maxHeight * 0.6,
                    color: Colors.black,
                    child: cube.Cube(
                      onSceneCreated: (cube.Scene scene) {
                        _scene = scene;
                        scene.camera.position.setValues(0, size, size * 1.5);
                        scene.camera.target.setValues(0, 0, 0);
                        _updateModel(); // Initial update
                      },
                    ),
                  ),
                  Container(
                    width: constraints.maxWidth > 600 ? 600 : constraints.maxWidth * 0.9,
                    padding: EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        DropdownButton<String>(
                          value: facilityType,
                          onChanged: (String? newValue) {
                            if (newValue != null) {
                              setState(() {
                                facilityType = newValue;
                                _updateModel();
                              });
                            }
                          },
                          items: <String>['Tennis Court', 'Swimming Pool']
                              .map<DropdownMenuItem<String>>((String value) {
                            return DropdownMenuItem<String>(
                              value: value,
                              child: Text(value),
                            );
                          }).toList(),
                        ),
                        SizedBox(height: 20),
                        Text('Number of Courts/Pools: $numberOfCourts'),
                        Slider(
                          value: numberOfCourts.toDouble(),
                          min: 1,
                          max: 4,
                          divisions: 3,
                          label: numberOfCourts.toString(),
                          onChanged: (double value) {
                            setState(() {
                              numberOfCourts = value.toInt();
                              _updateModel();
                            });
                          },
                        ),
                        SizedBox(height: 20),
                        Text('Size: ${size.toStringAsFixed(1)}m x ${size.toStringAsFixed(1)}m'),
                        Slider(
                          value: size,
                          min: 20.0,
                          max: 50.0,
                          divisions: 30,
                          label: size.toStringAsFixed(1),
                          onChanged: (double value) {
                            setState(() {
                              size = value;
                              _updateModel();
                            });
                          },
                        ),
                        SizedBox(height: 20),
                        Text('Features: ${features.join(', ')}'),
                        Wrap(
                          spacing: 8.0,
                          children: ['Lights', 'Flooring', 'Heating', 'Cooling', 'Doors']
                              .map((feature) => FilterChip(
                                    label: Text(feature),
                                    selected: features.contains(feature),
                                    onSelected: (bool selected) {
                                      setState(() {
                                        if (selected) {
                                          features.add(feature);
                                        } else {
                                          features.remove(feature);
                                        }
                                        _updateModel();
                                      });
                                    },
                                  ))
                              .toList(),
                        ),
                        SizedBox(height: 20),
                        Text('Dome Color'),
                        Container(
                          height: 50,
                          width: 50,
                          color: domeColor,
                          child: IconButton(
                            icon: Icon(Icons.color_lens),
                            onPressed: () async {
                              final Color? color = await showDialog(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: Text('Pick a Color'),
                                  content: SingleChildScrollView(
                                    child: ColorPicker(
                                      pickerColor: domeColor,
                                      onColorChanged: (Color color) {
                                        Navigator.pop(context, color);
                                      },
                                      showLabel: true,
                                      pickerAreaHeightPercent: 0.8,
                                    ),
                                  ),
                                  actions: [
                                    TextButton(
                                      child: Text('Cancel'),
                                      onPressed: () => Navigator.pop(context),
                                    ),
                                    TextButton(
                                      child: Text('OK'),
                                      onPressed: () => Navigator.pop(context, domeColor),
                                    ),
                                  ],
                                ),
                              );
                              if (color != null) {
                                setState(() {
                                  domeColor = color;
                                  _updateModel();
                                });
                              }
                            },
                          ),
                        ),
                        SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: () {
                            setState(() {
                              _updateModel();
                            });
                          },
                          child: Text('Create'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}