import 'dart:math';
import '../../core/constants/supermarkets.dart';
import '../../models/price_entry.dart';
import '../../models/price_history_point.dart';
import '../price_repository.dart';

class MockPriceRepository implements PriceRepository {
  static final _now = DateTime.now();

  // Realistic UK prices as of 2024-2025. Format: {productId: {supermarket: price}}
  static final Map<String, Map<Supermarket, double>> _prices = {
    // DAIRY
    'milk-semi-2l':        {Supermarket.tesco: 1.15, Supermarket.asda: 1.10, Supermarket.sainsburys: 1.20, Supermarket.aldi: 0.99, Supermarket.lidl: 0.99, Supermarket.morrisons: 1.15},
    'milk-semi-2l-crav':   {Supermarket.tesco: 1.90, Supermarket.asda: 1.85, Supermarket.sainsburys: 1.90, Supermarket.aldi: 1.79, Supermarket.lidl: 1.79, Supermarket.morrisons: 1.89},
    'milk-whole-1l':       {Supermarket.tesco: 0.75, Supermarket.asda: 0.72, Supermarket.sainsburys: 0.75, Supermarket.aldi: 0.65, Supermarket.lidl: 0.65, Supermarket.morrisons: 0.75},
    'milk-oat-1l':         {Supermarket.tesco: 1.30, Supermarket.asda: 1.25, Supermarket.sainsburys: 1.35, Supermarket.aldi: 1.09, Supermarket.lidl: 1.09, Supermarket.morrisons: 1.30},
    'milk-oat-oatly':      {Supermarket.tesco: 1.95, Supermarket.asda: 1.90, Supermarket.sainsburys: 1.95, Supermarket.aldi: 1.85, Supermarket.lidl: 1.85, Supermarket.morrisons: 1.95},
    'butter-250g':         {Supermarket.tesco: 1.55, Supermarket.asda: 1.49, Supermarket.sainsburys: 1.60, Supermarket.aldi: 1.35, Supermarket.lidl: 1.35, Supermarket.morrisons: 1.55},
    'butter-lurpak':       {Supermarket.tesco: 2.25, Supermarket.asda: 2.20, Supermarket.sainsburys: 2.25, Supermarket.aldi: 2.15, Supermarket.lidl: 2.15, Supermarket.morrisons: 2.25},
    'cheese-cheddar-400g': {Supermarket.tesco: 2.65, Supermarket.asda: 2.50, Supermarket.sainsburys: 2.70, Supermarket.aldi: 2.19, Supermarket.lidl: 2.19, Supermarket.morrisons: 2.60},
    'cheese-cathedral':    {Supermarket.tesco: 3.50, Supermarket.asda: 3.25, Supermarket.sainsburys: 3.50, Supermarket.aldi: 3.29, Supermarket.lidl: 3.29, Supermarket.morrisons: 3.45},
    'yoghurt-greek-500g':  {Supermarket.tesco: 1.10, Supermarket.asda: 1.05, Supermarket.sainsburys: 1.15, Supermarket.aldi: 0.89, Supermarket.lidl: 0.89, Supermarket.morrisons: 1.10},
    'yoghurt-fage':        {Supermarket.tesco: 2.00, Supermarket.asda: 1.95, Supermarket.sainsburys: 2.00, Supermarket.aldi: 1.89, Supermarket.lidl: 1.89, Supermarket.morrisons: 2.00},
    'eggs-free-range-10':  {Supermarket.tesco: 2.30, Supermarket.asda: 2.25, Supermarket.sainsburys: 2.35, Supermarket.aldi: 1.99, Supermarket.lidl: 1.99, Supermarket.morrisons: 2.30},
    'cream-double-300ml':  {Supermarket.tesco: 1.15, Supermarket.asda: 1.10, Supermarket.sainsburys: 1.20, Supermarket.aldi: 0.99, Supermarket.lidl: 0.99, Supermarket.morrisons: 1.15},

    // BAKERY
    'bread-white-800g':    {Supermarket.tesco: 0.65, Supermarket.asda: 0.55, Supermarket.sainsburys: 0.65, Supermarket.aldi: 0.44, Supermarket.lidl: 0.44, Supermarket.morrisons: 0.60},
    'bread-hovis-best':    {Supermarket.tesco: 1.40, Supermarket.asda: 1.35, Supermarket.sainsburys: 1.40, Supermarket.aldi: 1.29, Supermarket.lidl: 1.29, Supermarket.morrisons: 1.40},
    'bread-warburtons':    {Supermarket.tesco: 1.45, Supermarket.asda: 1.40, Supermarket.sainsburys: 1.45, Supermarket.aldi: 1.35, Supermarket.lidl: 1.35, Supermarket.morrisons: 1.45},
    'bread-wholemeal-800g':{Supermarket.tesco: 0.70, Supermarket.asda: 0.60, Supermarket.sainsburys: 0.70, Supermarket.aldi: 0.49, Supermarket.lidl: 0.49, Supermarket.morrisons: 0.65},
    'rolls-white-6':       {Supermarket.tesco: 0.75, Supermarket.asda: 0.70, Supermarket.sainsburys: 0.75, Supermarket.aldi: 0.55, Supermarket.lidl: 0.55, Supermarket.morrisons: 0.72},
    'wraps-plain-8':       {Supermarket.tesco: 0.95, Supermarket.asda: 0.90, Supermarket.sainsburys: 0.99, Supermarket.aldi: 0.79, Supermarket.lidl: 0.79, Supermarket.morrisons: 0.95},
    'crumpets-6':          {Supermarket.tesco: 0.55, Supermarket.asda: 0.50, Supermarket.sainsburys: 0.55, Supermarket.aldi: 0.39, Supermarket.lidl: 0.39, Supermarket.morrisons: 0.52},
    'croissants-4':        {Supermarket.tesco: 1.25, Supermarket.asda: 1.15, Supermarket.sainsburys: 1.30, Supermarket.aldi: 0.99, Supermarket.lidl: 0.99, Supermarket.morrisons: 1.20},

    // PRODUCE
    'bananas-bunch':       {Supermarket.tesco: 0.85, Supermarket.asda: 0.79, Supermarket.sainsburys: 0.85, Supermarket.aldi: 0.69, Supermarket.lidl: 0.69, Supermarket.morrisons: 0.82},
    'apples-braeburn-6':   {Supermarket.tesco: 1.50, Supermarket.asda: 1.45, Supermarket.sainsburys: 1.55, Supermarket.aldi: 1.29, Supermarket.lidl: 1.29, Supermarket.morrisons: 1.50},
    'strawberries-400g':   {Supermarket.tesco: 2.00, Supermarket.asda: 1.97, Supermarket.sainsburys: 2.25, Supermarket.aldi: 1.79, Supermarket.lidl: 1.79, Supermarket.morrisons: 2.00},
    'blueberries-150g':    {Supermarket.tesco: 2.00, Supermarket.asda: 1.75, Supermarket.sainsburys: 2.00, Supermarket.aldi: 1.49, Supermarket.lidl: 1.49, Supermarket.morrisons: 1.89},
    'avocado-2':           {Supermarket.tesco: 1.50, Supermarket.asda: 1.45, Supermarket.sainsburys: 1.60, Supermarket.aldi: 1.19, Supermarket.lidl: 1.19, Supermarket.morrisons: 1.49},
    'tomatoes-cherry-300g':{Supermarket.tesco: 1.10, Supermarket.asda: 0.99, Supermarket.sainsburys: 1.10, Supermarket.aldi: 0.85, Supermarket.lidl: 0.85, Supermarket.morrisons: 1.05},
    'potatoes-white-2.5kg':{Supermarket.tesco: 1.65, Supermarket.asda: 1.50, Supermarket.sainsburys: 1.75, Supermarket.aldi: 1.29, Supermarket.lidl: 1.29, Supermarket.morrisons: 1.55},
    'onions-brown-1kg':    {Supermarket.tesco: 0.85, Supermarket.asda: 0.79, Supermarket.sainsburys: 0.90, Supermarket.aldi: 0.65, Supermarket.lidl: 0.65, Supermarket.morrisons: 0.82},
    'carrots-1kg':         {Supermarket.tesco: 0.55, Supermarket.asda: 0.50, Supermarket.sainsburys: 0.55, Supermarket.aldi: 0.39, Supermarket.lidl: 0.39, Supermarket.morrisons: 0.52},
    'broccoli-head':       {Supermarket.tesco: 0.69, Supermarket.asda: 0.65, Supermarket.sainsburys: 0.70, Supermarket.aldi: 0.49, Supermarket.lidl: 0.49, Supermarket.morrisons: 0.65},
    'peppers-mixed-3':     {Supermarket.tesco: 1.30, Supermarket.asda: 1.20, Supermarket.sainsburys: 1.35, Supermarket.aldi: 0.99, Supermarket.lidl: 0.99, Supermarket.morrisons: 1.25},
    'cucumber-whole':      {Supermarket.tesco: 0.55, Supermarket.asda: 0.50, Supermarket.sainsburys: 0.55, Supermarket.aldi: 0.43, Supermarket.lidl: 0.43, Supermarket.morrisons: 0.52},
    'lettuce-iceberg':     {Supermarket.tesco: 0.65, Supermarket.asda: 0.59, Supermarket.sainsburys: 0.65, Supermarket.aldi: 0.49, Supermarket.lidl: 0.49, Supermarket.morrisons: 0.62},
    'mushrooms-250g':      {Supermarket.tesco: 0.85, Supermarket.asda: 0.79, Supermarket.sainsburys: 0.85, Supermarket.aldi: 0.69, Supermarket.lidl: 0.69, Supermarket.morrisons: 0.82},

    // MEAT
    'chicken-breast-1kg':  {Supermarket.tesco: 5.50, Supermarket.asda: 5.25, Supermarket.sainsburys: 5.75, Supermarket.aldi: 4.49, Supermarket.lidl: 4.49, Supermarket.morrisons: 5.50},
    'chicken-thighs-1kg':  {Supermarket.tesco: 3.75, Supermarket.asda: 3.50, Supermarket.sainsburys: 3.80, Supermarket.aldi: 3.19, Supermarket.lidl: 3.19, Supermarket.morrisons: 3.65},
    'mince-beef-500g':     {Supermarket.tesco: 2.70, Supermarket.asda: 2.49, Supermarket.sainsburys: 2.75, Supermarket.aldi: 2.29, Supermarket.lidl: 2.29, Supermarket.morrisons: 2.65},
    'mince-beef-5-500g':   {Supermarket.tesco: 3.50, Supermarket.asda: 3.25, Supermarket.sainsburys: 3.50, Supermarket.aldi: 2.99, Supermarket.lidl: 2.99, Supermarket.morrisons: 3.45},
    'bacon-smoked-300g':   {Supermarket.tesco: 2.35, Supermarket.asda: 2.25, Supermarket.sainsburys: 2.40, Supermarket.aldi: 1.99, Supermarket.lidl: 1.99, Supermarket.morrisons: 2.30},
    'sausages-pork-8':     {Supermarket.tesco: 1.85, Supermarket.asda: 1.75, Supermarket.sainsburys: 1.90, Supermarket.aldi: 1.55, Supermarket.lidl: 1.55, Supermarket.morrisons: 1.80},
    'salmon-fillets-2':    {Supermarket.tesco: 4.00, Supermarket.asda: 3.80, Supermarket.sainsburys: 4.25, Supermarket.aldi: 3.49, Supermarket.lidl: 3.49, Supermarket.morrisons: 4.00},
    'cod-fillets-2':       {Supermarket.tesco: 3.50, Supermarket.asda: 3.25, Supermarket.sainsburys: 3.75, Supermarket.aldi: 2.99, Supermarket.lidl: 2.99, Supermarket.morrisons: 3.50},
    'prawns-king-150g':    {Supermarket.tesco: 3.00, Supermarket.asda: 2.75, Supermarket.sainsburys: 3.00, Supermarket.aldi: 2.49, Supermarket.lidl: 2.49, Supermarket.morrisons: 2.89},

    // FROZEN
    'fish-fingers-10':     {Supermarket.tesco: 1.25, Supermarket.asda: 1.20, Supermarket.sainsburys: 1.30, Supermarket.aldi: 1.09, Supermarket.lidl: 1.09, Supermarket.morrisons: 1.25},
    'fish-fingers-birdseye':{Supermarket.tesco: 2.50, Supermarket.asda: 2.40, Supermarket.sainsburys: 2.50, Supermarket.aldi: 2.29, Supermarket.lidl: 2.29, Supermarket.morrisons: 2.45},
    'chips-oven-900g':     {Supermarket.tesco: 1.15, Supermarket.asda: 1.05, Supermarket.sainsburys: 1.15, Supermarket.aldi: 0.85, Supermarket.lidl: 0.85, Supermarket.morrisons: 1.10},
    'chips-mccain':        {Supermarket.tesco: 2.25, Supermarket.asda: 2.15, Supermarket.sainsburys: 2.30, Supermarket.aldi: 2.09, Supermarket.lidl: 2.09, Supermarket.morrisons: 2.25},
    'peas-frozen-900g':    {Supermarket.tesco: 1.00, Supermarket.asda: 0.95, Supermarket.sainsburys: 1.05, Supermarket.aldi: 0.79, Supermarket.lidl: 0.79, Supermarket.morrisons: 0.99},
    'pizza-margherita':    {Supermarket.tesco: 1.50, Supermarket.asda: 1.40, Supermarket.sainsburys: 1.55, Supermarket.aldi: 1.19, Supermarket.lidl: 1.19, Supermarket.morrisons: 1.45},
    'pizza-chicago-town':  {Supermarket.tesco: 2.50, Supermarket.asda: 2.35, Supermarket.sainsburys: 2.50, Supermarket.aldi: 2.29, Supermarket.lidl: 2.29, Supermarket.morrisons: 2.45},
    'ice-cream-vanilla-1l':{Supermarket.tesco: 1.25, Supermarket.asda: 1.15, Supermarket.sainsburys: 1.30, Supermarket.aldi: 0.99, Supermarket.lidl: 0.99, Supermarket.morrisons: 1.20},
    'ice-cream-bj':        {Supermarket.tesco: 4.50, Supermarket.asda: 4.00, Supermarket.sainsburys: 4.50, Supermarket.aldi: 4.25, Supermarket.lidl: 4.25, Supermarket.morrisons: 4.50},

    // PANTRY
    'pasta-penne-500g':    {Supermarket.tesco: 0.70, Supermarket.asda: 0.65, Supermarket.sainsburys: 0.70, Supermarket.aldi: 0.49, Supermarket.lidl: 0.49, Supermarket.morrisons: 0.68},
    'pasta-barilla':       {Supermarket.tesco: 1.50, Supermarket.asda: 1.45, Supermarket.sainsburys: 1.55, Supermarket.aldi: 1.39, Supermarket.lidl: 1.39, Supermarket.morrisons: 1.50},
    'rice-basmati-1kg':    {Supermarket.tesco: 1.60, Supermarket.asda: 1.50, Supermarket.sainsburys: 1.65, Supermarket.aldi: 1.29, Supermarket.lidl: 1.29, Supermarket.morrisons: 1.55},
    'rice-tilda':          {Supermarket.tesco: 2.75, Supermarket.asda: 2.65, Supermarket.sainsburys: 2.80, Supermarket.aldi: 2.49, Supermarket.lidl: 2.49, Supermarket.morrisons: 2.69},
    'beans-baked-420g':    {Supermarket.tesco: 0.35, Supermarket.asda: 0.32, Supermarket.sainsburys: 0.35, Supermarket.aldi: 0.29, Supermarket.lidl: 0.29, Supermarket.morrisons: 0.35},
    'beans-heinz':         {Supermarket.tesco: 1.10, Supermarket.asda: 1.00, Supermarket.sainsburys: 1.10, Supermarket.aldi: 0.99, Supermarket.lidl: 0.99, Supermarket.morrisons: 1.09},
    'tomatoes-chopped-400g':{Supermarket.tesco: 0.45, Supermarket.asda: 0.42, Supermarket.sainsburys: 0.50, Supermarket.aldi: 0.35, Supermarket.lidl: 0.35, Supermarket.morrisons: 0.45},
    'tuna-chunks-145g':    {Supermarket.tesco: 0.90, Supermarket.asda: 0.85, Supermarket.sainsburys: 0.95, Supermarket.aldi: 0.75, Supermarket.lidl: 0.75, Supermarket.morrisons: 0.89},
    'soup-tomato-400g':    {Supermarket.tesco: 0.45, Supermarket.asda: 0.40, Supermarket.sainsburys: 0.50, Supermarket.aldi: 0.35, Supermarket.lidl: 0.35, Supermarket.morrisons: 0.45},
    'soup-heinz-tomato':   {Supermarket.tesco: 1.20, Supermarket.asda: 1.10, Supermarket.sainsburys: 1.20, Supermarket.aldi: 1.09, Supermarket.lidl: 1.09, Supermarket.morrisons: 1.15},
    'cereal-cornflakes-500g':{Supermarket.tesco: 0.85, Supermarket.asda: 0.80, Supermarket.sainsburys: 0.90, Supermarket.aldi: 0.69, Supermarket.lidl: 0.69, Supermarket.morrisons: 0.85},
    'cereal-kelloggs-corn':{Supermarket.tesco: 2.50, Supermarket.asda: 2.40, Supermarket.sainsburys: 2.50, Supermarket.aldi: 2.29, Supermarket.lidl: 2.29, Supermarket.morrisons: 2.45},
    'cereal-weetabix-24':  {Supermarket.tesco: 3.00, Supermarket.asda: 2.85, Supermarket.sainsburys: 3.00, Supermarket.aldi: 2.79, Supermarket.lidl: 2.79, Supermarket.morrisons: 2.95},
    'oil-olive-500ml':     {Supermarket.tesco: 3.25, Supermarket.asda: 3.00, Supermarket.sainsburys: 3.50, Supermarket.aldi: 2.49, Supermarket.lidl: 2.49, Supermarket.morrisons: 3.15},
    'ketchup-heinz':       {Supermarket.tesco: 2.65, Supermarket.asda: 2.50, Supermarket.sainsburys: 2.65, Supermarket.aldi: 2.39, Supermarket.lidl: 2.39, Supermarket.morrisons: 2.59},
    'mayo-hellmanns':      {Supermarket.tesco: 2.50, Supermarket.asda: 2.35, Supermarket.sainsburys: 2.50, Supermarket.aldi: 2.25, Supermarket.lidl: 2.25, Supermarket.morrisons: 2.45},
    'peanut-butter-340g':  {Supermarket.tesco: 1.25, Supermarket.asda: 1.15, Supermarket.sainsburys: 1.30, Supermarket.aldi: 0.99, Supermarket.lidl: 0.99, Supermarket.morrisons: 1.20},
    'jam-strawberry-340g': {Supermarket.tesco: 0.95, Supermarket.asda: 0.89, Supermarket.sainsburys: 0.99, Supermarket.aldi: 0.69, Supermarket.lidl: 0.69, Supermarket.morrisons: 0.92},
    'sugar-granulated-1kg':{Supermarket.tesco: 0.89, Supermarket.asda: 0.85, Supermarket.sainsburys: 0.95, Supermarket.aldi: 0.75, Supermarket.lidl: 0.75, Supermarket.morrisons: 0.89},
    'flour-plain-1.5kg':   {Supermarket.tesco: 0.85, Supermarket.asda: 0.80, Supermarket.sainsburys: 0.90, Supermarket.aldi: 0.65, Supermarket.lidl: 0.65, Supermarket.morrisons: 0.82},

    // DRINKS
    'tea-pg-tips-80':      {Supermarket.tesco: 2.45, Supermarket.asda: 2.35, Supermarket.sainsburys: 2.50, Supermarket.aldi: 2.19, Supermarket.lidl: 2.19, Supermarket.morrisons: 2.45},
    'tea-yorkshire-80':    {Supermarket.tesco: 2.85, Supermarket.asda: 2.75, Supermarket.sainsburys: 2.85, Supermarket.aldi: 2.59, Supermarket.lidl: 2.59, Supermarket.morrisons: 2.80},
    'coffee-nescafe-200g': {Supermarket.tesco: 5.50, Supermarket.asda: 5.25, Supermarket.sainsburys: 5.50, Supermarket.aldi: 4.99, Supermarket.lidl: 4.99, Supermarket.morrisons: 5.45},
    'coffee-instant-200g': {Supermarket.tesco: 2.25, Supermarket.asda: 2.15, Supermarket.sainsburys: 2.30, Supermarket.aldi: 1.79, Supermarket.lidl: 1.79, Supermarket.morrisons: 2.20},
    'juice-orange-1l':     {Supermarket.tesco: 1.05, Supermarket.asda: 0.95, Supermarket.sainsburys: 1.10, Supermarket.aldi: 0.79, Supermarket.lidl: 0.79, Supermarket.morrisons: 1.00},
    'juice-tropicana':     {Supermarket.tesco: 2.50, Supermarket.asda: 2.35, Supermarket.sainsburys: 2.55, Supermarket.aldi: 2.29, Supermarket.lidl: 2.29, Supermarket.morrisons: 2.45},
    'coke-2l':             {Supermarket.tesco: 2.15, Supermarket.asda: 1.99, Supermarket.sainsburys: 2.15, Supermarket.aldi: 1.89, Supermarket.lidl: 1.89, Supermarket.morrisons: 2.10},
    'coke-zero-2l':        {Supermarket.tesco: 2.15, Supermarket.asda: 1.99, Supermarket.sainsburys: 2.15, Supermarket.aldi: 1.89, Supermarket.lidl: 1.89, Supermarket.morrisons: 2.10},
    'water-still-6x1.5l':  {Supermarket.tesco: 1.65, Supermarket.asda: 1.50, Supermarket.sainsburys: 1.75, Supermarket.aldi: 1.09, Supermarket.lidl: 1.09, Supermarket.morrisons: 1.55},
    'squash-robinsons-1l': {Supermarket.tesco: 1.85, Supermarket.asda: 1.75, Supermarket.sainsburys: 1.90, Supermarket.aldi: 1.59, Supermarket.lidl: 1.59, Supermarket.morrisons: 1.80},

    // SNACKS
    'crisps-walkers-6':    {Supermarket.tesco: 1.75, Supermarket.asda: 1.65, Supermarket.sainsburys: 1.75, Supermarket.aldi: 1.55, Supermarket.lidl: 1.55, Supermarket.morrisons: 1.75},
    'crisps-own-6':        {Supermarket.tesco: 0.85, Supermarket.asda: 0.79, Supermarket.sainsburys: 0.89, Supermarket.aldi: 0.65, Supermarket.lidl: 0.65, Supermarket.morrisons: 0.82},
    'chocolate-dairy-milk':{Supermarket.tesco: 1.85, Supermarket.asda: 1.75, Supermarket.sainsburys: 1.85, Supermarket.aldi: 1.65, Supermarket.lidl: 1.65, Supermarket.morrisons: 1.80},
    'chocolate-own-100g':  {Supermarket.tesco: 0.55, Supermarket.asda: 0.50, Supermarket.sainsburys: 0.60, Supermarket.aldi: 0.39, Supermarket.lidl: 0.39, Supermarket.morrisons: 0.52},
    'biscuits-digestive':  {Supermarket.tesco: 1.50, Supermarket.asda: 1.40, Supermarket.sainsburys: 1.50, Supermarket.aldi: 1.35, Supermarket.lidl: 1.35, Supermarket.morrisons: 1.49},
    'biscuits-own-400g':   {Supermarket.tesco: 0.55, Supermarket.asda: 0.50, Supermarket.sainsburys: 0.59, Supermarket.aldi: 0.39, Supermarket.lidl: 0.39, Supermarket.morrisons: 0.55},
    'nuts-mixed-200g':     {Supermarket.tesco: 2.00, Supermarket.asda: 1.85, Supermarket.sainsburys: 2.10, Supermarket.aldi: 1.59, Supermarket.lidl: 1.59, Supermarket.morrisons: 1.95},
    'popcorn-sweet-100g':  {Supermarket.tesco: 0.85, Supermarket.asda: 0.79, Supermarket.sainsburys: 0.89, Supermarket.aldi: 0.59, Supermarket.lidl: 0.59, Supermarket.morrisons: 0.82},

    // HOUSEHOLD
    'toilet-roll-9':       {Supermarket.tesco: 2.50, Supermarket.asda: 2.35, Supermarket.sainsburys: 2.60, Supermarket.aldi: 1.99, Supermarket.lidl: 1.99, Supermarket.morrisons: 2.45},
    'toilet-roll-andrex':  {Supermarket.tesco: 4.75, Supermarket.asda: 4.50, Supermarket.sainsburys: 4.75, Supermarket.aldi: 4.29, Supermarket.lidl: 4.29, Supermarket.morrisons: 4.65},
    'kitchen-roll-2':      {Supermarket.tesco: 1.25, Supermarket.asda: 1.15, Supermarket.sainsburys: 1.30, Supermarket.aldi: 0.99, Supermarket.lidl: 0.99, Supermarket.morrisons: 1.20},
    'washing-liquid-1.5l': {Supermarket.tesco: 0.85, Supermarket.asda: 0.79, Supermarket.sainsburys: 0.90, Supermarket.aldi: 0.65, Supermarket.lidl: 0.65, Supermarket.morrisons: 0.82},
    'washing-liquid-fairy':{Supermarket.tesco: 2.35, Supermarket.asda: 2.25, Supermarket.sainsburys: 2.40, Supermarket.aldi: 2.09, Supermarket.lidl: 2.09, Supermarket.morrisons: 2.35},
    'laundry-pods-30':     {Supermarket.tesco: 3.50, Supermarket.asda: 3.25, Supermarket.sainsburys: 3.75, Supermarket.aldi: 2.79, Supermarket.lidl: 2.79, Supermarket.morrisons: 3.45},
    'laundry-persil-30':   {Supermarket.tesco: 7.50, Supermarket.asda: 7.00, Supermarket.sainsburys: 7.50, Supermarket.aldi: 6.49, Supermarket.lidl: 6.49, Supermarket.morrisons: 7.25},
    'bin-bags-30':         {Supermarket.tesco: 1.00, Supermarket.asda: 0.95, Supermarket.sainsburys: 1.05, Supermarket.aldi: 0.79, Supermarket.lidl: 0.79, Supermarket.morrisons: 0.99},
    'cling-film-30m':      {Supermarket.tesco: 0.75, Supermarket.asda: 0.69, Supermarket.sainsburys: 0.80, Supermarket.aldi: 0.55, Supermarket.lidl: 0.55, Supermarket.morrisons: 0.72},
    'foil-10m':            {Supermarket.tesco: 0.75, Supermarket.asda: 0.70, Supermarket.sainsburys: 0.80, Supermarket.aldi: 0.59, Supermarket.lidl: 0.59, Supermarket.morrisons: 0.72},

    // BABY
    'nappies-size4-40':    {Supermarket.tesco: 4.00, Supermarket.asda: 3.75, Supermarket.sainsburys: 4.25, Supermarket.aldi: 3.29, Supermarket.lidl: 3.29, Supermarket.morrisons: 3.95},
    'nappies-pampers-40':  {Supermarket.tesco: 9.50, Supermarket.asda: 9.00, Supermarket.sainsburys: 9.50, Supermarket.aldi: 8.49, Supermarket.lidl: 8.49, Supermarket.morrisons: 9.25},
    'baby-wipes-64':       {Supermarket.tesco: 0.85, Supermarket.asda: 0.79, Supermarket.sainsburys: 0.90, Supermarket.aldi: 0.59, Supermarket.lidl: 0.59, Supermarket.morrisons: 0.82},
    'baby-food-stage1':    {Supermarket.tesco: 0.80, Supermarket.asda: 0.75, Supermarket.sainsburys: 0.85, Supermarket.aldi: 0.65, Supermarket.lidl: 0.65, Supermarket.morrisons: 0.79},

    // READY MEALS
    'ready-lasagne':       {Supermarket.tesco: 1.75, Supermarket.asda: 1.60, Supermarket.sainsburys: 1.85, Supermarket.aldi: 1.39, Supermarket.lidl: 1.39, Supermarket.morrisons: 1.70},
    'ready-curry-chicken': {Supermarket.tesco: 2.50, Supermarket.asda: 2.25, Supermarket.sainsburys: 2.50, Supermarket.aldi: 1.99, Supermarket.lidl: 1.99, Supermarket.morrisons: 2.40},
    'ready-mac-cheese':    {Supermarket.tesco: 1.50, Supermarket.asda: 1.40, Supermarket.sainsburys: 1.60, Supermarket.aldi: 1.19, Supermarket.lidl: 1.19, Supermarket.morrisons: 1.45},
    'soup-fresh-600ml':    {Supermarket.tesco: 2.00, Supermarket.asda: 1.85, Supermarket.sainsburys: 2.10, Supermarket.aldi: 1.59, Supermarket.lidl: 1.59, Supermarket.morrisons: 1.95},
    'sandwich-blt':        {Supermarket.tesco: 2.75, Supermarket.asda: 2.50, Supermarket.sainsburys: 3.00, Supermarket.aldi: 1.99, Supermarket.lidl: 1.99, Supermarket.morrisons: 2.65},

    // PERSONAL CARE
    'toothpaste-colgate':  {Supermarket.tesco: 2.00, Supermarket.asda: 1.85, Supermarket.sainsburys: 2.00, Supermarket.aldi: 1.49, Supermarket.lidl: 1.49, Supermarket.morrisons: 1.95},
    'shampoo-head-shoulders':{Supermarket.tesco: 3.50, Supermarket.asda: 3.25, Supermarket.sainsburys: 3.50, Supermarket.aldi: 2.99, Supermarket.lidl: 2.99, Supermarket.morrisons: 3.45},
    'deodorant-sure-250ml':{Supermarket.tesco: 2.75, Supermarket.asda: 2.50, Supermarket.sainsburys: 2.75, Supermarket.aldi: 2.29, Supermarket.lidl: 2.29, Supermarket.morrisons: 2.65},
    'soap-dove-100g':      {Supermarket.tesco: 1.10, Supermarket.asda: 0.99, Supermarket.sainsburys: 1.15, Supermarket.aldi: 0.79, Supermarket.lidl: 0.79, Supermarket.morrisons: 1.05},
  };

  // Promotional items
  static final Map<String, Map<Supermarket, String>> _promos = {
    'chicken-breast-1kg': {Supermarket.tesco: 'Clubcard Price'},
    'cheese-cathedral':   {Supermarket.asda: 'Rollback'},
    'coke-2l':            {Supermarket.tesco: 'Clubcard Price', Supermarket.asda: '2 for \u00A33.50'},
    'ice-cream-bj':       {Supermarket.sainsburys: 'Nectar Price'},
    'laundry-persil-30':  {Supermarket.tesco: 'Clubcard Price', Supermarket.morrisons: 'More Card Price'},
    'cereal-weetabix-24': {Supermarket.asda: 'Rollback'},
  };

  // Product weights for price-per-unit calculation (grams or ml)
  static const Map<String, double> _weights = {
    'milk-semi-2l': 2000, 'milk-semi-2l-crav': 2000, 'milk-whole-1l': 1000,
    'milk-oat-1l': 1000, 'milk-oat-oatly': 1000, 'butter-250g': 250,
    'butter-lurpak': 250, 'cheese-cheddar-400g': 400, 'cheese-cathedral': 350,
    'yoghurt-greek-500g': 500, 'yoghurt-fage': 500, 'cream-double-300ml': 300,
    'strawberries-400g': 400, 'blueberries-150g': 150, 'tomatoes-cherry-300g': 300,
    'potatoes-white-2.5kg': 2500, 'onions-brown-1kg': 1000, 'carrots-1kg': 1000,
    'mushrooms-250g': 250, 'chicken-breast-1kg': 1000, 'chicken-thighs-1kg': 1000,
    'mince-beef-500g': 500, 'mince-beef-5-500g': 500, 'bacon-smoked-300g': 300,
    'prawns-king-150g': 150, 'chips-oven-900g': 900, 'chips-mccain': 900,
    'peas-frozen-900g': 900, 'ice-cream-vanilla-1l': 1000, 'ice-cream-bj': 465,
    'pasta-penne-500g': 500, 'pasta-barilla': 500, 'rice-basmati-1kg': 1000,
    'rice-tilda': 1000, 'oil-olive-500ml': 500, 'peanut-butter-340g': 340,
    'jam-strawberry-340g': 340, 'sugar-granulated-1kg': 1000, 'flour-plain-1.5kg': 1500,
    'nuts-mixed-200g': 200, 'washing-liquid-1.5l': 1500, 'washing-liquid-fairy': 1350,
    'juice-orange-1l': 1000, 'juice-tropicana': 950, 'coke-2l': 2000,
    'coke-zero-2l': 2000, 'squash-robinsons-1l': 1000, 'coffee-nescafe-200g': 200,
    'coffee-instant-200g': 200,
  };

  PriceEntry _createEntry(String productId, Supermarket supermarket, double price) {
    final promo = _promos[productId]?[supermarket];
    final weight = _weights[productId];
    double? pricePerUnit;
    if (weight != null && weight > 0) {
      // Price per 100g or 100ml
      pricePerUnit = double.parse(((price / weight) * 100).toStringAsFixed(2));
    }
    return PriceEntry(
      productId: productId,
      supermarket: supermarket,
      price: price,
      pricePerUnit: pricePerUnit,
      timestamp: _now,
      isPromotional: promo != null,
      promotionDescription: promo,
    );
  }

  @override
  Map<Supermarket, PriceEntry> getPricesForProduct(String productId) {
    final prices = _prices[productId];
    if (prices == null) return {};
    return prices.map((store, price) =>
      MapEntry(store, _createEntry(productId, store, price)));
  }

  @override
  PriceEntry? getPrice(String productId, Supermarket supermarket) {
    final price = _prices[productId]?[supermarket];
    if (price == null) return null;
    return _createEntry(productId, supermarket, price);
  }

  @override
  double? getCheapestPrice(String productId) {
    final prices = _prices[productId];
    if (prices == null || prices.isEmpty) return null;
    return prices.values.reduce(min);
  }

  @override
  Supermarket? getCheapestStore(String productId) {
    final prices = _prices[productId];
    if (prices == null || prices.isEmpty) return null;
    Supermarket? cheapest;
    double? cheapestPrice;
    for (final entry in prices.entries) {
      if (cheapestPrice == null || entry.value < cheapestPrice) {
        cheapestPrice = entry.value;
        cheapest = entry.key;
      }
    }
    return cheapest;
  }

  @override
  List<PriceHistoryPoint> getPriceHistory(String productId, {int days = 30}) {
    final currentPrices = _prices[productId];
    if (currentPrices == null) return [];

    final rng = Random(productId.hashCode);
    final points = <PriceHistoryPoint>[];

    for (final store in Supermarket.values) {
      final basePrice = currentPrices[store];
      if (basePrice == null) continue;

      for (var i = days; i >= 0; i--) {
        final date = _now.subtract(Duration(days: i));
        // Generate realistic price fluctuations (within +/- 10%)
        final variation = (rng.nextDouble() - 0.5) * 0.2 * basePrice;
        final price = double.parse((basePrice + variation).toStringAsFixed(2));
        points.add(PriceHistoryPoint(
          price: price > 0 ? price : basePrice,
          date: date,
          supermarket: store,
        ));
      }
    }

    return points;
  }
}
