
import 'package:flutter/material.dart';

class MeteorShowerScreen
    extends StatelessWidget {

  const MeteorShowerScreen({
    super.key,
  });

  @override
  Widget build(BuildContext context) {

    final meteorShowers = [

      {
        'name': 'Perseids',
        'peak': 'August 12',
        'visibility': 'Excellent',
        'emoji': '☄️',
      },

      {
        'name': 'Leonids',
        'peak': 'November 17',
        'visibility': 'Good',
        'emoji': '🌠',
      },

      {
        'name': 'Geminids',
        'peak': 'December 14',
        'visibility': 'Amazing',
        'emoji': '✨',
      },
    ];

    return Scaffold(

      body: Container(

        decoration: const BoxDecoration(

          gradient: LinearGradient(

            colors: [

              Color(0xFF050816),

              Color(0xFF0B1028),

              Color(0xFF000000),
            ],

            begin: Alignment.topLeft,

            end: Alignment.bottomRight,
          ),
        ),

        child: SafeArea(

          child: Column(

            children: [

              Padding(

                padding:
                    const EdgeInsets.all(20),

                child: Row(

                  children: [

                    IconButton(

                      onPressed: () {

                        Navigator.pop(
                            context);
                      },

                      icon: const Icon(
                        Icons
                            .arrow_back_ios_new,
                      ),
                    ),

                    const Expanded(

                      child: Text(

                        'Meteor Shower Tracker',

                        style: TextStyle(

                          fontSize: 28,

                          fontWeight:
                              FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(

                child: ListView.builder(

                  itemCount:
                      meteorShowers.length,

                  itemBuilder:
                      (context, index) {

                    final meteor =
                        meteorShowers[index];

                    return Container(

                      margin:
                          const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),

                      padding:
                          const EdgeInsets.all(20),

                      decoration:
                          BoxDecoration(

                        borderRadius:
                            BorderRadius.circular(
                                24),

                        color: Colors.white
                            .withOpacity(0.05),

                        border: Border.all(
                          color: Colors.white
                              .withOpacity(0.08),
                        ),
                      ),

                      child: Column(

                        crossAxisAlignment:
                            CrossAxisAlignment
                                .start,

                        children: [

                          Text(

                            meteor['emoji']
                                as String,

                            style:
                                const TextStyle(
                              fontSize: 52,
                            ),
                          ),

                          const SizedBox(
                              height: 12),

                          Text(

                            meteor['name']
                                as String,

                            style:
                                const TextStyle(

                              fontSize: 28,

                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),

                          const SizedBox(
                              height: 10),

                          Text(

                            'Peak: ${meteor['peak']}',

                            style:
                                const TextStyle(
                              fontSize: 18,
                            ),
                          ),

                          const SizedBox(
                              height: 6),

                          Text(

                            'Visibility: ${meteor['visibility']}',

                            style:
                                const TextStyle(
                              fontSize: 18,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

