import 'package:flutter/material.dart';
import '../../utils/app_assets.dart';
import 'alphabet_game_screen.dart'; // To import VowelData and VowelAssetExample

final List<VowelData> kAlphabetData = [
  ...kVowels,
  // B
  VowelData(
    letter: 'B',
    sound:
        'como en ||${AppAssets.animalWhale}|| Ballena y ||${AppAssets.objBicycle}|| Bicicleta',
    color: Colors.blueAccent.shade700,
    colorLight: Colors.blue.shade50,
    examples: const [
      VowelAssetExample(assetPath: AppAssets.animalWhale, label: 'Ballena'),
      VowelAssetExample(assetPath: AppAssets.objBicycle, label: 'Bicicleta'),
      VowelAssetExample(assetPath: AppAssets.animalOwl, label: 'Búho'),
      VowelAssetExample(assetPath: AppAssets.objFireTruck, label: 'Bomberos'),
    ],
    tracingPath: 'B',
  ),
  // C
  VowelData(
    letter: 'C',
    sound:
        'como en ||${AppAssets.natureHouse}|| Casa y ||${AppAssets.animalRabbit}|| Conejo',
    color: Colors.redAccent.shade700,
    colorLight: Colors.red.shade50,
    examples: const [
      VowelAssetExample(assetPath: AppAssets.natureHouse, label: 'Casa'),
      VowelAssetExample(assetPath: AppAssets.animalRabbit, label: 'Conejo'),
      VowelAssetExample(assetPath: AppAssets.animalCrocodile, label: 'Cocodrilo'),
      VowelAssetExample(assetPath: AppAssets.animalCrab, label: 'Cangrejo'),
    ],
    tracingPath: 'C',
  ),
  // D
  VowelData(
    letter: 'D',
    sound:
        'como en ||${AppAssets.animalDolphin}|| Delfín y ||${AppAssets.animalDragon}|| Dragón',
    color: Colors.orangeAccent.shade700,
    colorLight: Colors.orange.shade50,
    examples: const [
      VowelAssetExample(assetPath: AppAssets.animalDolphin, label: 'Delfín'),
      VowelAssetExample(assetPath: AppAssets.animalDragon, label: 'Dragón'),
      VowelAssetExample(assetPath: AppAssets.foodDonut, label: 'Dona'),
      VowelAssetExample(assetPath: AppAssets.objDice, label: 'Dados'),
    ],
    tracingPath: 'D',
  ),
  // F
  VowelData(
    letter: 'F',
    sound:
        'como en ||${AppAssets.foodStrawberry}|| Fresa y ||${AppAssets.natureFlowerRose}|| Flor',
    color: Colors.pinkAccent.shade700,
    colorLight: Colors.pink.shade50,
    examples: const [
      VowelAssetExample(assetPath: AppAssets.foodStrawberry, label: 'Fresa'),
      VowelAssetExample(assetPath: AppAssets.natureFlowerRose, label: 'Flor'),
      VowelAssetExample(assetPath: AppAssets.objVan, label: 'Furgoneta'),
    ],
    tracingPath: 'F',
  ),
  // G
  VowelData(
    letter: 'G',
    sound:
        'como en ||${AppAssets.animalCat}|| Gato y ||${AppAssets.objGuitar}|| Guitarra',
    color: Colors.teal.shade600,
    colorLight: Colors.teal.shade50,
    examples: const [
      VowelAssetExample(assetPath: AppAssets.animalCat, label: 'Gato'),
      VowelAssetExample(assetPath: AppAssets.objGuitar, label: 'Guitarra'),
      VowelAssetExample(assetPath: AppAssets.uiBalloon, label: 'Globo'),
      VowelAssetExample(assetPath: AppAssets.foodCookie, label: 'Galleta'),
    ],
    tracingPath: 'G',
  ),
  // H
  VowelData(
    letter: 'H',
    sound:
        'como en ||${AppAssets.foodIceCream}|| Helado y ||${AppAssets.objHelicopter}|| Helicóptero',
    color: Colors.cyan.shade600,
    colorLight: Colors.cyan.shade50,
    examples: const [
      VowelAssetExample(assetPath: AppAssets.foodIceCream, label: 'Helado'),
      VowelAssetExample(assetPath: AppAssets.objHelicopter, label: 'Helicóptero'),
      VowelAssetExample(assetPath: AppAssets.foodBurger, label: 'Hamburguesa'),
      VowelAssetExample(assetPath: AppAssets.natureMushroom, label: 'Hongo'),
    ],
    tracingPath: 'H',
  ),
  // J
  VowelData(
    letter: 'J',
    sound:
        'como en ||${AppAssets.animalGiraffe}|| Jirafa y ||${AppAssets.foodTomato}|| Jitomate',
    color: Colors.amber.shade700,
    colorLight: Colors.amber.shade50,
    examples: const [
      VowelAssetExample(assetPath: AppAssets.animalGiraffe, label: 'Jirafa'),
      VowelAssetExample(assetPath: AppAssets.foodTomato, label: 'Jitomate'),
    ],
    tracingPath: 'J',
  ),
  // K
  VowelData(
    letter: 'K',
    sound:
        'como en ||${AppAssets.foodKiwi}|| Kiwi',
    color: Colors.lime.shade700,
    colorLight: Colors.lime.shade50,
    examples: const [
      VowelAssetExample(assetPath: AppAssets.foodKiwi, label: 'Kiwi'),
    ],
    tracingPath: 'K',
  ),
  // L
  VowelData(
    letter: 'L',
    sound:
        'como en ||${AppAssets.animalLion}|| León y ||${AppAssets.natureMoon}|| Luna',
    color: Colors.lightGreen.shade700,
    colorLight: Colors.lightGreen.shade50,
    examples: const [
      VowelAssetExample(assetPath: AppAssets.animalLion, label: 'León'),
      VowelAssetExample(assetPath: AppAssets.natureMoon, label: 'Luna'),
      VowelAssetExample(assetPath: AppAssets.foodLemon, label: 'Limón'),
      VowelAssetExample(assetPath: AppAssets.animalLobster, label: 'Langosta'),
    ],
    tracingPath: 'L',
  ),
  // M
  VowelData(
    letter: 'M',
    sound:
        'como en ||${AppAssets.foodApple}|| Manzana y ||${AppAssets.animalButterfly}|| Mariposa',
    color: Colors.redAccent,
    colorLight: Colors.red.shade50,
    examples: const [
      VowelAssetExample(assetPath: AppAssets.foodApple, label: 'Manzana'),
      VowelAssetExample(assetPath: AppAssets.animalButterfly, label: 'Mariposa'),
      VowelAssetExample(assetPath: AppAssets.animalBat, label: 'Murciélago'),
      VowelAssetExample(assetPath: AppAssets.foodCorn, label: 'Maíz'),
    ],
    tracingPath: 'M',
  ),
  // N
  VowelData(
    letter: 'N',
    sound:
        'como en ||${AppAssets.natureCloud}|| Nube y ||${AppAssets.foodOrange}|| Naranja',
    color: Colors.blueGrey.shade600,
    colorLight: Colors.blueGrey.shade50,
    examples: const [
      VowelAssetExample(assetPath: AppAssets.natureCloud, label: 'Nube'),
      VowelAssetExample(assetPath: AppAssets.foodOrange, label: 'Naranja'),
      VowelAssetExample(assetPath: AppAssets.natureNightCity, label: 'Noche'),
    ],
    tracingPath: 'N',
  ),
  // Ñ
  VowelData(
    letter: 'Ñ',
    sound:
        'contiene la ñ, como en ||${AppAssets.natureMountain}|| Montaña y ||${AppAssets.animalSpider}|| Araña',
    color: Colors.deepPurple.shade600,
    colorLight: Colors.deepPurple.shade50,
    examples: const [
      VowelAssetExample(assetPath: AppAssets.natureMountain, label: 'Montaña'),
      VowelAssetExample(assetPath: AppAssets.animalSpider, label: 'Araña'),
      VowelAssetExample(assetPath: AppAssets.foodPineapple, label: 'Piña'),
    ],
    tracingPath: 'Ñ',
  ),
  // P
  VowelData(
    letter: 'P',
    sound:
        'como en ||${AppAssets.animalDog}|| Perro y ||${AppAssets.animalPenguin}|| Pingüino',
    color: Colors.indigo.shade600,
    colorLight: Colors.indigo.shade50,
    examples: const [
      VowelAssetExample(assetPath: AppAssets.animalDog, label: 'Perro'),
      VowelAssetExample(assetPath: AppAssets.animalPenguin, label: 'Pingüino'),
      VowelAssetExample(assetPath: AppAssets.animalFish, label: 'Pez'),
      VowelAssetExample(assetPath: AppAssets.foodPizza, label: 'Pizza'),
    ],
    tracingPath: 'P',
  ),
  // Q
  VowelData(
    letter: 'Q',
    sound:
        'como en ||${AppAssets.foodCheese}|| Queso',
    color: Colors.yellow.shade800,
    colorLight: Colors.yellow.shade50,
    examples: const [
      VowelAssetExample(assetPath: AppAssets.foodCheese, label: 'Queso'),
    ],
    tracingPath: 'Q',
  ),
  // R
  VowelData(
    letter: 'R',
    sound:
        'como en ||${AppAssets.animalFrog}|| Rana y ||${AppAssets.natureFlowerRose}|| Rosa',
    color: Colors.red.shade800,
    colorLight: Colors.red.shade50,
    examples: const [
      VowelAssetExample(assetPath: AppAssets.animalFrog, label: 'Rana'),
      VowelAssetExample(assetPath: AppAssets.natureFlowerRose, label: 'Rosa'),
    ],
    tracingPath: 'R',
  ),
  // S
  VowelData(
    letter: 'S',
    sound:
        'como en ||${AppAssets.natureSun}|| Sol y ||${AppAssets.animalSnake}|| Serpiente',
    color: Colors.orange.shade800,
    colorLight: Colors.orange.shade50,
    examples: const [
      VowelAssetExample(assetPath: AppAssets.natureSun, label: 'Sol'),
      VowelAssetExample(assetPath: AppAssets.animalSnake, label: 'Serpiente'),
      VowelAssetExample(assetPath: AppAssets.foodWatermelon, label: 'Sandía'),
      VowelAssetExample(assetPath: AppAssets.objSaxophone, label: 'Saxofón'),
    ],
    tracingPath: 'S',
  ),
  // T
  VowelData(
    letter: 'T',
    sound:
        'como en ||${AppAssets.objTrain}|| Tren y ||${AppAssets.animalTurtle}|| Tortuga',
    color: Colors.brown.shade600,
    colorLight: Colors.brown.shade50,
    examples: const [
      VowelAssetExample(assetPath: AppAssets.objTrain, label: 'Tren'),
      VowelAssetExample(assetPath: AppAssets.animalTurtle, label: 'Tortuga'),
      VowelAssetExample(assetPath: AppAssets.animalShark, label: 'Tiburón'),
      VowelAssetExample(assetPath: AppAssets.objTrumpet, label: 'Trompeta'),
    ],
    tracingPath: 'T',
  ),
  // V
  VowelData(
    letter: 'V',
    sound:
        'como en ||${AppAssets.animalCow}|| Vaca y ||${AppAssets.objViolin}|| Violín',
    color: Colors.pink.shade600,
    colorLight: Colors.pink.shade50,
    examples: const [
      VowelAssetExample(assetPath: AppAssets.animalCow, label: 'Vaca'),
      VowelAssetExample(assetPath: AppAssets.objViolin, label: 'Violín'),
      VowelAssetExample(assetPath: AppAssets.objVan, label: 'Vehículo'),
    ],
    tracingPath: 'V',
  ),
  // W
  VowelData(
    letter: 'W',
    sound:
        'como en ||${AppAssets.foodKiwi}|| Kiwi (contiene W)',
    color: Colors.teal.shade800,
    colorLight: Colors.teal.shade50,
    examples: const [
      VowelAssetExample(assetPath: AppAssets.foodKiwi, label: 'Kiwi'),
    ],
    tracingPath: 'W',
  ),
  // X
  VowelData(
    letter: 'X',
    sound:
        'contiene la x, como en ||${AppAssets.objSaxophone}|| Saxofón y ||${AppAssets.objTaxi}|| Taxi',
    color: Colors.grey.shade800,
    colorLight: Colors.grey.shade200,
    examples: const [
      VowelAssetExample(assetPath: AppAssets.objSaxophone, label: 'Saxofón'),
      VowelAssetExample(assetPath: AppAssets.objTaxi, label: 'Taxi'),
    ],
    tracingPath: 'X',
  ),
  // Y
  VowelData(
    letter: 'Y',
    sound:
        'como en ||${AppAssets.objCruiser}|| Yate',
    color: Colors.cyan.shade800,
    colorLight: Colors.cyan.shade50,
    examples: const [
      VowelAssetExample(assetPath: AppAssets.objCruiser, label: 'Yate'),
    ],
    tracingPath: 'Y',
  ),
  // Z
  VowelData(
    letter: 'Z',
    sound:
        'como en ||${AppAssets.foodCarrot}|| Zanahoria',
    color: Colors.purple.shade800,
    colorLight: Colors.purple.shade50,
    examples: const [
      VowelAssetExample(assetPath: AppAssets.foodCarrot, label: 'Zanahoria'),
    ],
    tracingPath: 'Z',
  ),
];

// Helper to get exactly 27 entries ordered A-Z
final List<VowelData> kAlphabetDataOrdered = () {
  final list = List<VowelData>.from(kAlphabetData);
  const order = 'ABCDEFGHIJKLMNÑOPQRSTUVWXYZ';
  list.sort((a, b) => order.indexOf(a.letter).compareTo(order.indexOf(b.letter)));
  return list;
}();

// Helper mappings for balloons and drag/drop games
final Map<String, List<String>> kAlphabetStartAssets = {
  for (var entry in kAlphabetDataOrdered)
    entry.letter: entry.examples.map((e) => e.assetPath).toList(),
};
