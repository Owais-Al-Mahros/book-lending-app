import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:mobile/features/pages/colors.dart';
import 'package:mobile/features/pages/home_page/book_details_page.dart';
import 'package:mobile/features/pages/home_page/book_service.dart';
import 'package:mobile/models/book.dart';
import 'package:mobile/models/user.dart';

class HomeTabPage extends StatefulWidget {
  final User user;
  const HomeTabPage({super.key, required this.user});

  @override
  State<HomeTabPage> createState() => _HomeTabPageState();
}

class _HomeTabPageState extends State<HomeTabPage> {
  int selectedCategories = 0;
  @override
  Widget build(BuildContext context) {
    final categories = ['All', 'Novels', 'Science', 'History', 'Self-help'];
    return ListView(
      children: [
        SizedBox(height: 5),
        ListTile(
          tileColor: Colors.transparent,
          contentPadding: const EdgeInsets.all(16),
          leading: CircleAvatar(
            backgroundColor: MyColors.basicColor,
            radius: 40,
            child: Text(
              widget.user.name.isNotEmpty
                  ? widget.user.name[0].toUpperCase()
                  : '?',
              style: const TextStyle(fontSize: 22, color: MyColors.color3),
            ),
          ),
          title: Text(
            'Hello, ${widget.user.name}',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          subtitle: Text(
            "What would you like to read today?",
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
          ),
          trailing: IconButton(
            onPressed: () {},
            icon: Icon(Icons.notifications_none, size: 40),
          ),
        ),
        SizedBox(height: 3),
        SizedBox(
          height: 30,
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final bool isSelected = selectedCategories == index;
              return InkWell(
                onTap: () {
                  setState(() {
                    selectedCategories = index;
                  });
                },
                child: Container(
                  margin: EdgeInsets.only(right: 15),
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  decoration: BoxDecoration(
                    color: isSelected ? MyColors.basicColor : MyColors.color3,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Center(
                    child: Text(
                      categories[index],
                      style: TextStyle(
                        color: isSelected
                            ? MyColors.color3
                            : MyColors.basicColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        SizedBox(height: 3),
        Padding(
          padding: EdgeInsetsGeometry.all(16),
          child: Text(
            "Most borrowed",
            style: TextStyle(
              color: MyColors.basicColor,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        SizedBox(height: 3),
        FutureBuilder(
          future: getAllBooks(),
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              List<BookModel> books = snapshot.data!;
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  childAspectRatio: 0.72,
                ),
                itemCount: books.length,
                itemBuilder: (context, index) {
                  final book = books[index];

                  return InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => BookDetailsPage(book: book),
                        ),
                      );
                    },
                    child: Card(
                      color: MyColors.color3,
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Image.network(
                                book.bookImage,
                                fit: BoxFit.cover,
                                width: double.infinity,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              book.bookName,
                              maxLines: 2,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(book.bookAuther),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            } else if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(
                child: Padding(
                  padding: EdgeInsetsGeometry.symmetric(vertical: 160),
                  child: SizedBox(
                    height: 30,
                    width: 30,
                    child: CircularProgressIndicator(
                      color: MyColors.basicColor,
                    ),
                  ),
                ),
              );
            } else {
              return Center(
                child: Padding(
                  padding: EdgeInsetsGeometry.symmetric(vertical: 160),
                  child: Text("Error, faild to fecth data ...",style: TextStyle(color: MyColors.basicColor,fontSize: 20,fontWeight: FontWeight.bold),),
                  ),
                );
              
            }
          },
        ),
      ],
    );
  }
}
