import 'package:carousel_slider/carousel_slider.dart';
import 'package:dots_indicator/dots_indicator.dart';
import 'package:grocery_flutter/components/create_item_select_category_dialog.dart';
import 'package:grocery_flutter/http/grocery-list/grocery_list_controller.dart';
import 'package:grocery_flutter/http/requests/request_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grocery_flutter/components/image_source_button.dart';
import 'package:grocery_flutter/components/show_error.dart';
import 'package:grocery_flutter/http/item/item_controller.dart';
import 'package:grocery_flutter/http/recipe/create_recipe_model.dart';
import 'package:grocery_flutter/http/recipe/recipe_controller.dart';
import 'package:grocery_flutter/http/social/request_result.dart';
import 'package:grocery_flutter/pages/complex_forms/create_recipe/create_recipe_args.dart';
import 'package:grocery_flutter/models/grocery_list_item_display.dart';
import 'package:grocery_flutter/pages/complex_forms/create_recipe/widgets/ingredient_selection.dart';
import 'package:grocery_flutter/pages/complex_forms/create_recipe/widgets/selected_ingredients.dart';
import 'package:image_picker/image_picker.dart';

class CreateRecipePage extends ConsumerStatefulWidget {
  const CreateRecipePage({super.key});

  @override
  ConsumerState<CreateRecipePage> createState() => _CreateRecipePageState();
}

class _CreateRecipePageState extends ConsumerState<CreateRecipePage> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController instructionsController = TextEditingController();
  final TextEditingController searchQueryController = TextEditingController();

  final ImagePicker _picker = ImagePicker();
  final _formKey = GlobalKey<FormState>();

  List<Uint8List> imageBytes = List.empty(growable: true);
  List<Image> imageViews = List.empty(growable: true);

  List<GroceryListItemDisplay> selectedIngredients = List.empty(growable: true);

  late CreateRecipeArgs? args;

  final carouselController = CarouselSliderController();

  int currentPage = 0;
  String query = "";

  bool canSubmit() {
    return (_formKey.currentState?.validate() ?? false) &&
        selectedIngredients.isNotEmpty;
  }

  Future<void> submit() async {
    final response = await createRecipe(
      CreateRecipeModel(
        name: nameController.text,
        description: descriptionController.text,
        instructions: instructionsController.text,
        pictures: imageBytes,
        items: selectedIngredients,
      ),
    );
    if (!mounted) return;
    if (response is RequestSuccess) {
      Navigator.of(context).pop();
    } else {
      showError(context, response as RequestError);
    }
    ref.invalidate(getAllRecipesProvider);
  }

  void clearSearchQuery() {
    searchQueryController.clear();
    setState(() {
      query = "";
    });
  }

  void showSelectImageSource() {
    if (!context.mounted) return;
    showModalBottomSheet(
      context: context,
      builder:
          (context) => Padding(
            padding: const EdgeInsets.only(bottom: 30, top: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ImageSourceButton(
                  icon: Icons.photo,
                  label: "Gallery",
                  onPressed: () => selectImage(context, ImageSource.gallery),
                ),
                ImageSourceButton(
                  icon: Icons.camera_alt,
                  label: "Camera",
                  onPressed: () => selectImage(context, ImageSource.camera),
                ),
              ],
            ),
          ),
    );
  }

  Future<void> selectImage(BuildContext context, ImageSource source) async {
    if (source == ImageSource.camera) {
      final pickedFile = await _picker.pickImage(source: ImageSource.camera);
      if (pickedFile != null) {
        final fileBytes = await pickedFile.readAsBytes();
        if (context.mounted) {
          setState(() {
            imageBytes.add(fileBytes);
            imageViews.add(Image.memory(fileBytes));
          });
          Navigator.of(context).pop();
        }
      }
    } else {
      final pickedFiles = await _picker.pickMultiImage();
      if (pickedFiles.isNotEmpty) {
        final List<Uint8List> filesBytes = List.empty(growable: true);
        for (int i = 0; i < pickedFiles.length; i++) {
          final bytes = await pickedFiles[i].readAsBytes();
          filesBytes.add(bytes);
        }
        if (context.mounted) {
          setState(() {
            imageBytes.addAll(filesBytes);
            imageViews.addAll(filesBytes.map((e) => Image.memory(e)));
          });
          Navigator.of(context).pop();
        }
      }
    }
  }

  void removeItem(GroceryListItemDisplay item) {
    setState(() => selectedIngredients.remove(item));
  }

  void addItem(GroceryListItemDisplay newItem) {
    // if an ingredient is already selected, increment that one instead

    final existingIngredientIndex = selectedIngredients.indexWhere(
      (item) => item.id == newItem.id,
    );
    if (existingIngredientIndex >= 0) {
      incrementItem(existingIngredientIndex);
      return;
    }

    setState(() => selectedIngredients.add(newItem));
  }

  void incrementItem(int i) {
    setState(() {
      final item = selectedIngredients[i];
      selectedIngredients[i] = item.copyWith(quantity: item.quantity + 1);
    });
  }

  void decrementItem(int i) {
    setState(() {
      final item = selectedIngredients[i];
      selectedIngredients[i] = item.copyWith(quantity: item.quantity - 1);
    });
  }

  Future<void> showImage(var img) => showDialog(
    context: context,
    builder: (ctx) {
      return GestureDetector(
        onTap: () => Navigator.of(ctx).pop(),
        child: Padding(padding: const EdgeInsets.all(20), child: img),
      );
    },
  );

  // ELEMENTS

  @override
  Widget build(BuildContext context) {
    args = ModalRoute.of(context)!.settings.arguments as CreateRecipeArgs;

    final searchResults = ref.watch(searchItemsProvider(query));

    var addImageButton = GestureDetector(
      onTap: () => showSelectImageSource(),
      child: Container(
        constraints: BoxConstraints.tight(const Size.fromHeight(200)),
        decoration: BoxDecoration(
          borderRadius: const BorderRadius.all(Radius.circular(10)),
          color: Theme.of(context).colorScheme.secondaryContainer,
        ),
        child: const Icon(Icons.add_photo_alternate, size: 100),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('New recipe')),
      body: Padding(
        padding: const EdgeInsets.all(15),
        child: ListView(
          children: [
            Column(
              children: [
                CarouselSlider(
                  options: CarouselOptions(
                    viewportFraction: 0.95,
                    enlargeCenterPage: true,
                    aspectRatio: 3 / 2,
                    onPageChanged: (index, reason) {
                      setState(() {
                        currentPage = index;
                      });
                    },
                  ),
                  items:
                      imageViews
                          .map<Widget>(
                            (img) => GestureDetector(
                              onTap: () => showImage(img),
                              child: img,
                            ),
                          )
                          .followedBy([addImageButton])
                          .toList(),
                ),

                const SizedBox.square(dimension: 6),
                Container(
                  padding: const EdgeInsets.all(2),
                  decoration: ShapeDecoration(
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.all(Radius.circular(11)),
                    ),
                  ),
                  child: DotsIndicator(
                    dotsCount: imageBytes.length + 1,
                    position: currentPage.toDouble(),
                    onTap:
                        (position) =>
                            carouselController.animateToPage(position),

                    decorator: DotsDecorator(
                      activeColor: Theme.of(context).colorScheme.primary,
                      size: Size.square(6),
                      activeSize: Size.square(8),
                    ),
                  ),
                ),
              ],
            ),
            Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUnfocus,
              child: Column(
                spacing: 10,
                children: [
                  TextFormField(
                    validator: (item) {
                      if (item == null || item.isEmpty) {
                        return "Name should not be empty";
                      }
                      return null;
                    },
                    controller: nameController,
                    decoration: const InputDecoration(
                      border: UnderlineInputBorder(),
                      labelText: "Name",
                    ),
                  ),
                  TextFormField(
                    controller: descriptionController,
                    validator: (item) {
                      if (item == null || item.isEmpty) {
                        return "Give a short description of the recipe.";
                      }
                      return null;
                    },
                    decoration: const InputDecoration(
                      border: UnderlineInputBorder(),
                      labelText: "Description",
                    ),
                  ),
                  TextFormField(
                    keyboardType: TextInputType.multiline,
                    validator: (item) {
                      if (item == null || item.isEmpty) {
                        return "A recipe needs instructions :)";
                      }
                      return null;
                    },
                    maxLines: 15,
                    minLines: 1,
                    controller: instructionsController,
                    decoration: const InputDecoration(
                      border: UnderlineInputBorder(),
                      labelText: "Instructions",
                    ),
                  ),

                  Container(
                    decoration: ShapeDecoration(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.all(Radius.circular(11)),
                      ),
                      color: Theme.of(context).colorScheme.surfaceContainerHigh,
                    ),
                    padding: EdgeInsets.all(10),
                    child: Column(
                      children: <Widget>[
                        Text(
                          "Ingredients:",
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Expanded(
                              child: TextField(
                                controller: searchQueryController,
                                decoration: InputDecoration(
                                  hintText: "Search",
                                  icon: Icon(Icons.search),
                                ),
                                onChanged: (value) {
                                  setState(() {
                                    query = value;
                                  });
                                },
                              ),
                            ),
                            IconButton(
                              onPressed: () {
                                showDialog(
                                  context: context,
                                  builder:
                                      (context) =>
                                          CreateItemSelectCategoryDialog((x) {
                                            ref.invalidate(
                                              getItemsInGroupProvider,
                                            );
                                            ref.invalidate(
                                              getRequestedItemsProvider,
                                            );
                                            ref.invalidate(getAllListsProvider);
                                            ref.invalidate(searchItemsProvider);
                                          }),
                                );
                              },
                              icon: Icon(Icons.add),
                            ),
                          ],
                        ),
                        query.isEmpty
                            ? SelectedIngredients(
                              selectedIngredients: selectedIngredients,
                              onRemoveItem: removeItem,
                              onDecrementItem: decrementItem,
                              onIncrementItem: incrementItem,
                            )
                            : IngredientSelection(
                              searchIngredientsResults: searchResults,
                              onAddItem: (e) {
                                addItem(e);
                                clearSearchQuery();
                              },
                            ),
                      ],
                    ),
                  ),
                  FilledButton(
                    onPressed: canSubmit() ? () => submit() : null,
                    child: const Text("Submit"),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
