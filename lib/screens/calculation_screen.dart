import 'package:flutter/material.dart';
import 'package:omar/models/item.dart';
import 'package:omar/services/firestore_service.dart';
import 'package:omar/widgets/custom_text_field.dart';
import 'package:omar/widgets/custom_button.dart';
import 'package:omar/widgets/custom_app_bar.dart'; // Import CustomAppBar

class CalculationScreen extends StatefulWidget {
  const CalculationScreen({super.key});

  @override
  State<CalculationScreen> createState() => _CalculationScreenState();
}

// Enum for Redeau Calculation Options
enum RedeauCalculationOption { Default, ZeroRedeau, OnlyRedeau }

class _CalculationScreenState extends State<CalculationScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  final _formKey = GlobalKey<FormState>();

  // Input controllers
  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _widthController = TextEditingController();
  final TextEditingController _increaseController = TextEditingController();
  final TextEditingController _percentageController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();

  // Selected values for dropdowns
  Item? _selectedFrameType;
  Item? _selectedWindowDoorType;
  String? _selectedCalculationType;

  // Calculation result and equation
  double _calculatedResult = 0.0;
  String _calculationEquation = '';
  String _accessoryCostBreakdown = '';
  String _redeauCostBreakdown = ''; // New: For redeau numeric result
  String _baseCalculationBreakdown = '';
  String _percentageBreakdown = '';
  String _quantityBreakdown = '';
  bool _showResult = false; // controls opacity
  RedeauCalculationOption _selectedRedeauOption = RedeauCalculationOption.Default; // State for radio buttons


  // Calculation types based on home.html
  final List<String> _calculationTypes = [
    'شباك بو فردة',
    'شباك بو فردتين',
    'باب بو فردة',
    'باب بو فردتين',
    'شباك او باب متحرك',
  ];

  @override
  void dispose() {
    _heightController.dispose();
    _widthController.dispose();
    _increaseController.dispose();
    _percentageController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  String _accessoryCostEquation = '';
  String _baseCalcEquation = '';
  String _percentageCalcEquation = '';
  String _quantityCalcEquation = '';
  String _redeauCostEquation = ''; // New: For redeau formula string

  List<Item> _currentAccessories = [];       // new
  List<Item> _currentRedeauAccessories = []; // new

  void _performCalculation(
    List<Item> accessories,
    List<Item> redeauAccessories,
  ) {
    if (_formKey.currentState!.validate()) {
      // remember for display
      setState(() {
        _currentAccessories = accessories;
        _currentRedeauAccessories = redeauAccessories;
      });
      setState(() => _showResult = false); // reset before new calc

      // --- Input Parsing ---
      final double height = double.tryParse(_heightController.text) ?? 0.0;
      final double width = double.tryParse(_widthController.text) ?? 0.0;
      final double increase = double.tryParse(_increaseController.text) ?? 0.0;
      final double percentage = double.tryParse(_percentageController.text) ?? 0.0;
      final int quantity = int.tryParse(_quantityController.text) ?? 0;

      if (_selectedCalculationType == null) {
        // Handle case where calculation type is not selected
        return;
      }

      final double barPrice1 = _selectedFrameType?.price ?? 0.0;
      final double barPrice2 = _selectedWindowDoorType?.price ?? 0.0;

      // Extract accessory prices from the fetched list
      final Map<String, double> accessoryPricesMap = {
        for (var item in accessories) item.name: item.price,
      };

      final Map<String, double> redeauPricesMap = {
        for (var item in redeauAccessories) item.name: item.price,
      };

      // Define individual accessory price variables based on the map
      final double Cremon = accessoryPricesMap['Cremon'] ?? 0;
      final double Piquette = accessoryPricesMap['Piquette'] ?? 0;
      final double KitCremon = accessoryPricesMap['Kit Cremon'] ?? 0;
      final double Ecair = accessoryPricesMap['Ecair'] ?? 0;
      final double Pomelle = accessoryPricesMap['Pomelle'] ?? 0;
      final double Bouchon112 = accessoryPricesMap['Bouchon 112'] ?? 0;
      final double Serrure = accessoryPricesMap['Serrure'] ?? 0;
      final double Silcon = accessoryPricesMap['Silcon'] ?? 0;
      final double JoinBaitement = accessoryPricesMap['Join Baitement'] ?? 0;
      final double JoinVitrage = accessoryPricesMap['Join Vitrage'] ?? 0;
      final double Vitrage = accessoryPricesMap['Vitrage'] ?? 0;
      final double KitVerro = accessoryPricesMap['Kit Verro'] ?? 0;
      final double Galet = accessoryPricesMap['Galet'] ?? 0;
      final double Fermeture = accessoryPricesMap['Fermeture'] ?? 0;
      final double Accessory40112 = accessoryPricesMap['40112'] ?? 0;
      final double Accessory22112 = accessoryPricesMap['22112'] ?? 0;
      final double Accessory166 = accessoryPricesMap['166'] ?? 0;
      final double Accessory154 = accessoryPricesMap['154'] ?? 0;

      final double RolangeAxe = redeauPricesMap['Rolange axe'] ?? 0;
      final double Axe = redeauPricesMap['axe'] ?? 0;
      final double Moteur = redeauPricesMap['moteur'] ?? 0;
      final double Tirent = redeauPricesMap['tirent'] ?? 0;
      final double Glissiere = redeauPricesMap['glissiére'] ?? 0;
      final double Lamet = redeauPricesMap['lamet'] ?? 0;
      final double LameFinale = redeauPricesMap['Lame finale'] ?? 0;

      // --- Initial Redeau Calculation & Equation ---
      final double initialTotalRedeau = RolangeAxe + (Axe * (width - 0.1)) + Moteur + (2 * Tirent) + (Glissiere * (height * 2 + 0.12)) +
          Lamet * (((height + 0.11) / 5.5) * width) + LameFinale * width;

      // Construct the redeau cost equation string
      final String redeauEquation =
          'RolangeAxe(${RolangeAxe.toStringAsFixed(2)}) + '
          'Axe(${Axe.toStringAsFixed(2)}) * (${width.toStringAsFixed(2)} - 0.1) + '
          'Moteur(${Moteur.toStringAsFixed(2)}) + '
          'Tirent(${Tirent.toStringAsFixed(2)}) * 2 + '
          'Glissiere(${Glissiere.toStringAsFixed(2)}) * (${height.toStringAsFixed(2)} * 2 + 0.12) + '
          'Lamet(${Lamet.toStringAsFixed(2)}) * (((${height.toStringAsFixed(2)} + 0.11) / 5.5) * ${width.toStringAsFixed(2)}) + '
          'LameFinale(${LameFinale.toStringAsFixed(2)}) * ${width.toStringAsFixed(2)}';


      // --- Handle "Only Redeau" Case ---
      if (_selectedRedeauOption == RedeauCalculationOption.OnlyRedeau) {
        final double finalResult = initialTotalRedeau * quantity;
        setState(() {
          _calculatedResult = finalResult;
          _showResult = true;
          _calculationEquation = 'Total Redeau (${initialTotalRedeau.toStringAsFixed(2)}) * Quantity ($quantity)';
          _accessoryCostBreakdown = ''; // Clear other breakdowns
          _redeauCostBreakdown = initialTotalRedeau.toStringAsFixed(2); // Keep redeau breakdown
          _baseCalculationBreakdown = '';
          _percentageBreakdown = '';
          _quantityBreakdown = finalResult.toStringAsFixed(2); // Show final result here
          _accessoryCostEquation = '';
          _redeauCostEquation = redeauEquation; // Keep redeau equation
          _baseCalcEquation = '';
          _percentageCalcEquation = '';
          _quantityCalcEquation = _calculationEquation; // Use the simplified equation
        });
        return; // Exit calculation early
      }

      // --- Determine Effective Redeau for Default/Zero Cases ---
      final double effectiveTotalRedeau = _selectedRedeauOption == RedeauCalculationOption.ZeroRedeau
          ? 0.0
          : initialTotalRedeau;

      // --- Accessory and Base Calculation ---
      double accessoryCost = 0.0;
      double calculatedValue = 0.0;

      switch (_selectedCalculationType) {
        case 'شباك بو فردة':
          accessoryCost = (Cremon + KitCremon + Ecair * 8 + Pomelle * 2 + Silcon + (JoinBaitement * (height + width) * 4)) +
              (JoinVitrage * (height + width) * 4) + Vitrage * (height * width);
           calculatedValue = ((height + width) * 2 + increase) * barPrice1 + ((height + width) * 2) * barPrice2 + accessoryCost + effectiveTotalRedeau;
          break;
        case 'شباك بو فردتين':
          accessoryCost = Cremon + KitCremon + Ecair * 12 + Pomelle * 4 + Bouchon112 * 2 + Silcon + (JoinBaitement * ((height + width) * 4 + height * 2)) +
              (JoinVitrage * ((height + width) * 4 + height * 2)) + Vitrage * (height * width) + KitVerro + Accessory40112 * height;
           calculatedValue = ((height + width) * 2 + increase) * barPrice1 + ((height * 4 + width * 2)) * barPrice2 + accessoryCost + effectiveTotalRedeau;
         break;
       case 'باب بو فردة':
          accessoryCost = Ecair * 12 + Pomelle * 4 + Silcon + (JoinBaitement * ((height + width) * 4 + height * 2)) +
              (JoinVitrage * ((height + width) * 4 + height * 2)) + Vitrage * (height * width) + Galet * 4 + Fermeture * 2 + Accessory22112 * 2 * height;
           calculatedValue = ((height + width) * 2 + increase) * barPrice1 + ((height + width) * 2) * barPrice2 + accessoryCost + effectiveTotalRedeau;
         break;
       case 'باب بو فردتين':
          accessoryCost = (Piquette + Ecair * 4 + Pomelle * 3 + Serrure + Silcon + (JoinBaitement * (height + width) * 4)) +
              (JoinVitrage * (height + width) * 4) + Vitrage * (height * width) + Accessory166 * (width * 2 + (width + height) * 2) + Accessory154 * height * width;
           calculatedValue = ((height + width) * 2 + increase) * barPrice1 + ((height * 4 + width * 2)) * barPrice2 + accessoryCost + effectiveTotalRedeau;
         break;
       case 'شباك او باب متحرك':
          accessoryCost = Piquette + Ecair * 6 + Pomelle * 6 + Bouchon112 + Serrure + Silcon + (JoinBaitement * ((height + width) * 4 + height * 2)) +
              (JoinVitrage * ((height + width) * 4 + height * 2)) + Vitrage * (height * width) + Accessory40112 * height + Accessory166 * (width * 2 + (height + width) * 2) + Accessory154 * width * 2;
           calculatedValue = ((height + width) * 2 + increase) * barPrice1 + ((height * 4 + width * 2)) * barPrice2 + accessoryCost + effectiveTotalRedeau;
         break;
     }

      // Apply percentage increase
      if (percentage > 0) {
        calculatedValue = calculatedValue * (1 + percentage / 100);
      }

      // Apply quantity
      calculatedValue = calculatedValue * quantity;


      // Construct the equation string
      String equation = '';
      String accessoryCostEquation = '';
      String baseCalculationEquation = '';

      // Build accessory cost equation based on type
      switch (_selectedCalculationType) {
        case 'شباك بو فردة':
          accessoryCostEquation =
            'Cremon(${Cremon.toStringAsFixed(2)}) + KitCremon(${KitCremon.toStringAsFixed(2)}) + '
            'Ecair(${Ecair.toStringAsFixed(2)})×8 + Pomelle(${Pomelle.toStringAsFixed(2)})×2 + '
            'Silcon(${Silcon.toStringAsFixed(2)}) + JoinBaitement(${JoinBaitement.toStringAsFixed(2)})×'
              '(${height.toStringAsFixed(2)}+${width.toStringAsFixed(2)})×4 + '
            'JoinVitrage(${JoinVitrage.toStringAsFixed(2)})×(${height.toStringAsFixed(2)}+${width.toStringAsFixed(2)})×4 + '
            'Vitrage(${Vitrage.toStringAsFixed(2)})×(${height.toStringAsFixed(2)}×${width.toStringAsFixed(2)})';

          baseCalculationEquation =
            '(((${height.toStringAsFixed(2)} + ${width.toStringAsFixed(2)}) * 2 + ${increase.toStringAsFixed(2)}) '
            '* ${barPrice1.toStringAsFixed(2)}) + '
            '(((${height.toStringAsFixed(2)} + ${width.toStringAsFixed(2)}) * 2) '
            '* ${barPrice2.toStringAsFixed(2)})) + '
            '${accessoryCost.toStringAsFixed(2)} + ${effectiveTotalRedeau.toStringAsFixed(2)}';
          break;
        case 'شباك بو فردتين':
          accessoryCostEquation =
            'Cremon(${Cremon.toStringAsFixed(2)}) + KitCremon(${KitCremon.toStringAsFixed(2)}) + '
            'Ecair(${Ecair.toStringAsFixed(2)})×12 + Pomelle(${Pomelle.toStringAsFixed(2)})×4 + '
            'Bouchon112(${Bouchon112.toStringAsFixed(2)})×2 + Silcon(${Silcon.toStringAsFixed(2)}) + '
            'JoinBaitement(${JoinBaitement.toStringAsFixed(2)})×((${height.toStringAsFixed(2)}+${width.toStringAsFixed(2)})×4 + ${height.toStringAsFixed(2)}×2) + '
            'JoinVitrage(${JoinVitrage.toStringAsFixed(2)})×((${height.toStringAsFixed(2)}+${width.toStringAsFixed(2)})×4 + ${height.toStringAsFixed(2)}×2) + '
            'Vitrage(${Vitrage.toStringAsFixed(2)})×(${height.toStringAsFixed(2)}×${width.toStringAsFixed(2)}) + '
            'KitVerro(${KitVerro.toStringAsFixed(2)}) + Accessory40112(${Accessory40112.toStringAsFixed(2)})×${height.toStringAsFixed(2)}';
          baseCalculationEquation =
            '((((${height.toStringAsFixed(2)} + ${width.toStringAsFixed(2)}) * 2) + ${increase.toStringAsFixed(2)}) '
            '* ${barPrice1.toStringAsFixed(2)}) + '
            '((((${height.toStringAsFixed(2)} * 4 ) + (${width.toStringAsFixed(2)} * 2))) '
            '* ${barPrice2.toStringAsFixed(2)}) + ${accessoryCost.toStringAsFixed(2)} + ${effectiveTotalRedeau.toStringAsFixed(2)}';
          break;
        case 'باب بو فردة':
          accessoryCostEquation =
            'Ecair(${Ecair.toStringAsFixed(2)})×12 + Pomelle(${Pomelle.toStringAsFixed(2)})×4 + Silcon(${Silcon.toStringAsFixed(2)}) + '
            'JoinBaitement(${JoinBaitement.toStringAsFixed(2)})×((${height.toStringAsFixed(2)}+${width.toStringAsFixed(2)})×4 + ${height.toStringAsFixed(2)}×2) + '
            'JoinVitrage(${JoinVitrage.toStringAsFixed(2)})×((${height.toStringAsFixed(2)}+${width.toStringAsFixed(2)})×4 + ${height.toStringAsFixed(2)}×2) + '
            'Vitrage(${Vitrage.toStringAsFixed(2)})×(${height.toStringAsFixed(2)}×${width.toStringAsFixed(2)}) + '
            'Galet(${Galet.toStringAsFixed(2)})×4 + Fermeture(${Fermeture.toStringAsFixed(2)})×2 + Accessory22112(${Accessory22112.toStringAsFixed(2)})×2×${height.toStringAsFixed(2)}';
          baseCalculationEquation =
            '(((${height.toStringAsFixed(2)} + ${width.toStringAsFixed(2)}) * 2 + ${increase.toStringAsFixed(2)}) '
            '* ${barPrice1.toStringAsFixed(2)}) + '
            '(((${height.toStringAsFixed(2)} + ${width.toStringAsFixed(2)}) * 2) '
            '* ${barPrice2.toStringAsFixed(2)}) + ${accessoryCost.toStringAsFixed(2)} + ${effectiveTotalRedeau.toStringAsFixed(2)}';
          break;
        case 'باب بو فردتين':
          accessoryCostEquation =
            'Piquette(${Piquette.toStringAsFixed(2)}) + Ecair(${Ecair.toStringAsFixed(2)})×4 + Pomelle(${Pomelle.toStringAsFixed(2)})×3 + '
            'Serrure(${Serrure.toStringAsFixed(2)}) + Silcon(${Silcon.toStringAsFixed(2)}) + '
            'JoinBaitement(${JoinBaitement.toStringAsFixed(2)})×(${height.toStringAsFixed(2)}+${width.toStringAsFixed(2)})×4 + '
            'JoinVitrage(${JoinVitrage.toStringAsFixed(2)})×(${height.toStringAsFixed(2)}+${width.toStringAsFixed(2)})×4 + '
            'Vitrage(${Vitrage.toStringAsFixed(2)})×(${height.toStringAsFixed(2)}×${width.toStringAsFixed(2)}) + '
            'Accessory166(${Accessory166.toStringAsFixed(2)})×(${width.toStringAsFixed(2)}×2 + (${width.toStringAsFixed(2)}+${height.toStringAsFixed(2)})×2) + '
            'Accessory154(${Accessory154.toStringAsFixed(2)})×${height.toStringAsFixed(2)}×${width.toStringAsFixed(2)}';
          baseCalculationEquation =
            '(((${height.toStringAsFixed(2)} + ${width.toStringAsFixed(2)}) * 2 + ${increase.toStringAsFixed(2)}) '
            '* ${barPrice1.toStringAsFixed(2)}) + '
            '(((${height.toStringAsFixed(2)} * 4 + ${width.toStringAsFixed(2)} * 2)) '
            '* ${barPrice2.toStringAsFixed(2)}) + ${accessoryCost.toStringAsFixed(2)} + ${effectiveTotalRedeau.toStringAsFixed(2)}';
          break;
        case 'شباك او باب متحرك':
          accessoryCostEquation =
            'Piquette(${Piquette.toStringAsFixed(2)}) + Ecair(${Ecair.toStringAsFixed(2)})×6 + Pomelle(${Pomelle.toStringAsFixed(2)})×6 + '
            'Bouchon112(${Bouchon112.toStringAsFixed(2)}) + Serrure(${Serrure.toStringAsFixed(2)}) + Silcon(${Silcon.toStringAsFixed(2)}) + '
            'JoinBaitement(${JoinBaitement.toStringAsFixed(2)})×((${height.toStringAsFixed(2)}+${width.toStringAsFixed(2)})×4 + ${height.toStringAsFixed(2)}×2) + '
            'JoinVitrage(${JoinVitrage.toStringAsFixed(2)})×((${height.toStringAsFixed(2)}+${width.toStringAsFixed(2)})×4 + ${height.toStringAsFixed(2)}×2) + '
            'Vitrage(${Vitrage.toStringAsFixed(2)})×(${height.toStringAsFixed(2)}×${width.toStringAsFixed(2)}) + '
            'Accessory40112(${Accessory40112.toStringAsFixed(2)})×${height.toStringAsFixed(2)} + '
            'Accessory166(${Accessory166.toStringAsFixed(2)})×(${width.toStringAsFixed(2)}×2 + (${height.toStringAsFixed(2)}+${width.toStringAsFixed(2)})×2) + '
            'Accessory154(${Accessory154.toStringAsFixed(2)})×${width.toStringAsFixed(2)}×2';
          baseCalculationEquation =
            '(((${height.toStringAsFixed(2)} + ${width.toStringAsFixed(2)}) * 2 + ${increase.toStringAsFixed(2)}) '
            '* ${barPrice1.toStringAsFixed(2)}) + '
            '(((${height.toStringAsFixed(2)} * 4 + ${width.toStringAsFixed(2)} * 2)) '
            '* ${barPrice2.toStringAsFixed(2)}) + ${accessoryCost.toStringAsFixed(2)} + ${effectiveTotalRedeau.toStringAsFixed(2)}';
          break;
      }

      // Replace accessoryCost and totalredeau placeholders with their calculated values/equations
      // Assign base calculation equation
      _baseCalcEquation = baseCalculationEquation.replaceAll('accessoryCost', accessoryCost.toStringAsFixed(2)).replaceAll('effectiveTotalRedeau', effectiveTotalRedeau.toStringAsFixed(2));

      // Add percentage and quantity
      String currentEquation = _baseCalcEquation; // Start with the base equation
      if (percentage > 0) {
        _percentageCalcEquation = '(${currentEquation}) * (1 + ${percentage.toStringAsFixed(2)} / 100)';
        currentEquation = _percentageCalcEquation; // Update for the next step
      } else {
        _percentageCalcEquation = ''; // Ensure it's empty if no percentage
      }

      _quantityCalcEquation = '(${currentEquation}) * ${quantity}';
      equation = _quantityCalcEquation; // The final equation


      // After computing all numeric values...
      final double baseTotal = ((height + width) * 2 + increase) * barPrice1 +
          ((height * 4 + width * 2)) * barPrice2 +
          accessoryCost +
          effectiveTotalRedeau; // Use effective redeau here
      final double afterPercent =
          percentage > 0 ? baseTotal * (1 + percentage / 100) : baseTotal;
      final double finalTotal = afterPercent * quantity;

      setState(() {
        _calculatedResult = finalTotal;
        _showResult = true;

        // only numeric strings, two decimals
        _accessoryCostBreakdown  = accessoryCost.toStringAsFixed(2);
        // Clear redeau breakdown if ZeroRedeau is selected, otherwise assign it
        _redeauCostBreakdown = _selectedRedeauOption == RedeauCalculationOption.ZeroRedeau
            ? ''
            : initialTotalRedeau.toStringAsFixed(2);
        _baseCalculationBreakdown = baseTotal.toStringAsFixed(2);
        _percentageBreakdown     = percentage > 0
            ? afterPercent.toStringAsFixed(2)
            : '';
        _quantityBreakdown       = finalTotal.toStringAsFixed(2);

        // keep formula strings as before but without English prefix
        // e.g. only the interpolated string
        // ...existing assignments for _accessoryCostEquation, etc...
        _accessoryCostEquation = accessoryCostEquation;
        // Clear redeau equation if ZeroRedeau is selected
        _redeauCostEquation = _selectedRedeauOption == RedeauCalculationOption.ZeroRedeau
            ? ''
            : redeauEquation;
        _calculationEquation   = equation; // Final calculation equation
      });
    }
  }

  Widget _buildDetailRow(String title, String formula, String result) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        const SizedBox(height: 4),
        Text(formula,
          style: TextStyle(fontSize: 12, color: Colors.black87)),
        if (result.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(result,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar( // Use CustomAppBar
        title: 'حساب التكلفة', // Pass the title
        appBar: AppBar(), // Pass a dummy AppBar for preferredSize
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Card(
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    Text(
                      'أدخل التفاصيل',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: Theme.of(context).primaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    // Row 1: height & width
                    Row(
                      children: [
                        Expanded(
                          child: CustomTextField(
                            controller: _heightController,
                            hintText: 'الارتفاع (م)',
                            keyboardType: TextInputType.number,
                            prefixIcon: const Icon(Icons.height),
                            validator: (v) => v!.isEmpty ? 'أدخل الارتفاع' : null,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: CustomTextField(
                            controller: _widthController,
                            hintText: 'العرض (م)',
                            keyboardType: TextInputType.number,
                            prefixIcon: const Icon(Icons.straighten),
                            validator: (v) => v!.isEmpty ? 'أدخل العرض' : null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Row 2: increase & percentage
                    Row(
                      children: [
                        Expanded(
                          child: CustomTextField(
                            controller: _increaseController,
                            hintText: 'الزيادة',
                            keyboardType: TextInputType.number,
                            prefixIcon: const Icon(Icons.add),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: CustomTextField(
                            controller: _percentageController,
                            hintText: 'النسبة % ',
                            keyboardType: TextInputType.number,
                            prefixIcon: const Icon(Icons.percent),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      controller: _quantityController,
                      hintText: 'العدد',
                      keyboardType: TextInputType.number,
                      prefixIcon: const Icon(Icons.format_list_numbered), // added
                      validator: (val) => val!.isEmpty ? 'أدخل العدد' : null,
                      textAlign: TextAlign.right, // Add right alignment for Arabic text
                    ),
                    const SizedBox(height: 16.0),
                    
                    // add label for frame‐type dropdown
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        'نوع الطولة الكادر',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),

                    // Dropdown for Frame Type
                    StreamBuilder<List<Item>>(
                      stream: _firestoreService.getBars(),
                      builder: (context, snapshot) {
                        final bars = snapshot.data ?? [];                        // no loader
                        return DropdownButtonFormField<Item>(
                          decoration: const InputDecoration(
                            hintText: 'اختر نوع الطولة الكادر',
                          ),
                          value: _selectedFrameType,
                          items: [
                            const DropdownMenuItem<Item>(
                              value: null,
                              child: Text('لا شيء'),
                            ),
                            ...bars.map((bar) {
                              return DropdownMenuItem<Item>(
                                value: bar,
                                child: Text(bar.name),
                              );
                            }).toList(),
                          ],
                          onChanged: (value) {
                            setState(() {
                              _selectedFrameType = value;
                            });
                          },
                          validator: (value) => null, // Allow null value
                        );
                      },
                    ),
                    const SizedBox(height: 16.0),

                    // add label for window/door‐type dropdown
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        'نوع الطولة الشباك او الباب',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),

                    // Dropdown for Window/Door Type
                    StreamBuilder<List<Item>>(
                      stream: _firestoreService.getBars(), // Assuming window/door types also come from 'bars' collection
                      builder: (context, snapshot) {
                        final bars = snapshot.data ?? [];                        // no loader
                        return DropdownButtonFormField<Item>(
                          decoration: const InputDecoration(
                            hintText: 'اختر نوع الطولة الشباك او الباب',
                          ),
                          value: _selectedWindowDoorType,
                          items: [
                            const DropdownMenuItem<Item>(
                              value: null,
                              child: Text('لا شيء'),
                            ),
                            ...bars.map((bar) {
                              return DropdownMenuItem<Item>(
                                value: bar,
                                child: Text(bar.name),
                              );
                            }).toList(),
                          ],
                          onChanged: (value) {
                            setState(() {
                              _selectedWindowDoorType = value;
                            });
                          },
                          validator: (value) => null, // Allow null value
                        );
                      },
                    ),
                    const SizedBox(height: 16.0),
                    // Dropdown for Calculation Type
                    DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        hintText: 'اختر نوع الحساب',
                      ),
                      value: _selectedCalculationType,
                      items: _calculationTypes.map((type) {
                        return DropdownMenuItem<String>(
                          value: type,
                          child: Text(type),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedCalculationType = value;
                        });
                      },
                      validator: (value) => value == null ? 'اختر نوع الحساب' : null,
                    ),
                    const SizedBox(height: 16.0), // Space before radio buttons

                    // --- Redeau Calculation Options ---
                    const Divider(), // Visual separator
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: Text(
                        'خيار حساب الريدو',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    // Horizontal Radio Buttons
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Expanded(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center, // Center radio + text
                            children: [
                              Radio<RedeauCalculationOption>(
                                value: RedeauCalculationOption.Default,
                                groupValue: _selectedRedeauOption,
                                onChanged: (RedeauCalculationOption? value) {
                                  setState(() {
                                    _selectedRedeauOption = value!;
                                  });
                                },
                                visualDensity: VisualDensity.compact, // Make it smaller
                              ),
                              const Text('مع الريدو', style: TextStyle(fontSize: 12)), // Shorter Arabic label
                              const SizedBox(width: 4), // Small space
                            ],
                          ),
                        ),
                        Expanded(
                          child: Row(
                             mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Radio<RedeauCalculationOption>(
                                value: RedeauCalculationOption.ZeroRedeau,
                                groupValue: _selectedRedeauOption,
                                onChanged: (RedeauCalculationOption? value) {
                                  setState(() {
                                    _selectedRedeauOption = value!;
                                  });
                                },
                                visualDensity: VisualDensity.compact,
                              ),
                              const Text('بدون ريدو', style: TextStyle(fontSize: 12)), // Shorter Arabic label
                              const SizedBox(width: 4),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Row(
                             mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Radio<RedeauCalculationOption>(
                                value: RedeauCalculationOption.OnlyRedeau,
                                groupValue: _selectedRedeauOption,
                                onChanged: (RedeauCalculationOption? value) {
                                  setState(() {
                                    _selectedRedeauOption = value!;
                                  });
                                },
                                visualDensity: VisualDensity.compact,
                              ),
                              const Text('ريدو فقط', style: TextStyle(fontSize: 12)), // Shorter Arabic label
                              const SizedBox(width: 4),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Divider(), // Visual separator
                    const SizedBox(height: 16.0), // Space after radio buttons


                    // Fetch accessories and redeau accessories before calculation
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () async {
                          // fetch both streams’ latest values then call _performCalculation(...)
                          final accessories = (await _firestoreService.getAccessories().first);
                          final redeau = (await _firestoreService.getRedeauAccessories().first);
                          _performCalculation(accessories, redeau);
                        },
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 50),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        child: const Text('حساب'),
                      ),
                    ),
                    const SizedBox(height: 24),
                    AnimatedOpacity(
                      opacity: _showResult ? 1.0 : 0.0,
                      duration: const Duration(milliseconds: 300),
                      child: Text(
                        'التكلفة المحسوبة: ${_calculatedResult.toStringAsFixed(2)} دينار',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: Theme.of(context).primaryColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16.0), // Add spacing
                    // modern detail panels
                    ExpansionTile(
                      title: Text(
                        'تفاصيل الحساب',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      tilePadding: EdgeInsets.zero,
                      childrenPadding: EdgeInsets.zero,
                      children: [
                        ExpansionPanelList.radio(
                          elevation: 0,
                          dividerColor: Colors.grey[300],
                          children: [
                            ExpansionPanelRadio(
                              value: 'acc',
                              headerBuilder: (_, __) => ListTile(
                                title: Text('تكلفة الملحقات'),
                                trailing: Text(_accessoryCostBreakdown),
                              ),
                              body: Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 8),
                                child: Text(
                                  _accessoryCostEquation,
                                  style: TextStyle(
                                      fontFamily: 'monospace', fontSize: 12),
                                ),
                              ),
                            ),
                            // Keep Redeau Cost Panel always visible
                            ExpansionPanelRadio(
                              value: 'redeau', // Unique value
                              headerBuilder: (_, __) => ListTile(
                                title: Text('تكلفة الريدو'), // Title
                                trailing: Text(_redeauCostBreakdown), // Numeric result
                              ),
                              body: Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 8),
                                child: Text(
                                  _redeauCostEquation, // Formula string
                                  style: TextStyle(
                                      fontFamily: 'monospace', fontSize: 12),
                                ),
                              ),
                            ),
                            ExpansionPanelRadio(
                              value: 'base',
                              headerBuilder: (_, __) => ListTile(
                                title: Text('الحساب الأساسي'),
                                trailing: Text(_baseCalculationBreakdown),
                              ),
                              body: Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 8),
                                child: Text(
                                  _baseCalcEquation,
                                  style: TextStyle(
                                      fontFamily: 'monospace', fontSize: 12),
                                ),
                              ),
                            ),
                            // Keep Percentage Panel always visible
                            ExpansionPanelRadio(
                              value: 'percent',
                              headerBuilder: (_, __) => ListTile(
                                  title: Text('بعد النسبة المئوية'),
                                  trailing: Text(_percentageBreakdown),
                                ),
                                body: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 8),
                                  child: Text(
                                    _percentageCalcEquation,
                                    style: TextStyle(
                                        fontFamily: 'monospace', fontSize: 12),
                                  ),
                                ),
                              ),
                            ExpansionPanelRadio(
                              value: 'qty',
                              headerBuilder: (_, __) => ListTile(
                                title: Text('بعد العدد'),
                                trailing: Text(_quantityBreakdown),
                              ),
                              body: Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 8),
                                child: Text(
                                  _quantityCalcEquation,
                                  style: TextStyle(
                                      fontFamily: 'monospace', fontSize: 12),
                                ),
                              ),
                            ),
                            ExpansionPanelRadio(
                              value: 'final',
                              headerBuilder: (_, __) => ListTile(
                                title: Text('التكلفة النهائية'),
                                trailing: Text(
                                  _calculatedResult.toStringAsFixed(2),
                                  style: const TextStyle(color: Colors.teal),
                                ),
                              ),
                              body: Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 8),
                                child: Text(
                                  _calculationEquation,
                                  style: TextStyle(
                                      fontFamily: 'monospace', fontSize: 12),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}