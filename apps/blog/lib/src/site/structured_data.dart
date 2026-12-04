import 'dart:convert';

import 'package:blog/src/content/post.dart';
import 'package:blog/src/content/post_library.dart';
import 'package:blog/src/site/blog_strings.dart';
import 'package:blog/src/site/page_meta.dart';
import 'package:blog/src/site/site_paths.dart';
import 'package:blog/src/site_config.dart';
import 'package:legal_facts/legal_facts.dart';

/// The JSON-LD (schema.org) of [page], as the text of its `<script
/// type="application/ld+json">`: a `BlogPosting` and a `BreadcrumbList` on a
/// post, a `Blog` and a `BreadcrumbList` on a home page, nothing on a 404.
///
/// The block is data, not code: a browser never runs it, and a policy of
/// `default-src 'self'` does not block it. `https://schema.org` in
/// `@context` is a vocabulary identifier that no browser or crawler
/// requests. `<` is escaped, so the text can never close its own element.
String? structuredDataJson(PageMeta page, PostLibrary library) {
  if (page.noIndex) return null;
  final post = page.post;
  final graph = [
    if (post != null) _blogPosting(post, page) else _blog(page, library),
    _breadcrumbs(page),
  ];
  final data = <String, Object?>{
    '@context': 'https://schema.org',
    '@graph': graph,
  };

  return const JsonEncoder().convert(data).replaceAll('<', r'\u003c');
}

/// The page's share card as an `ImageObject`, with its size and its
/// alternative text.
Map<String, Object?> _image(PageMeta page) => {
  '@type': 'ImageObject',
  'url': absoluteUrl(page.imagePath),
  'width': shareCardWidth,
  'height': shareCardHeight,
  'caption': page.imageAlt,
};

Map<String, Object?> _publisher() => {
  '@type': 'Organization',
  'name': LegalFacts.companyName,
  'url': mainSiteUrl,
};

Map<String, Object?> _blogPosting(Post post, PageMeta page) => {
  '@type': 'BlogPosting',
  'headline': post.title,
  'description': post.description,
  'inLanguage': post.locale.code,
  'url': page.canonicalUrl,
  'datePublished': post.isoDate,
  'dateModified': post.isoModified,
  'mainEntityOfPage': {'@type': 'WebPage', '@id': page.canonicalUrl},
  'image': [_image(page)],
  'author': _publisher(),
  'publisher': _publisher(),
};

Map<String, Object?> _blog(PageMeta page, PostLibrary library) => {
  '@type': 'Blog',
  'name': page.title,
  'description': page.description,
  'inLanguage': page.locale.code,
  'url': page.canonicalUrl,
  'image': [_image(page)],
  'publisher': _publisher(),
  'blogPost': [
    for (final post in library.postsFor(page.locale))
      {
        '@type': 'BlogPosting',
        'headline': post.title,
        'url': absoluteUrl(post.path),
        'datePublished': post.isoDate,
      },
  ],
};

Map<String, Object?> _breadcrumbs(PageMeta page) {
  final home = absoluteUrl(homePath(page.locale));
  final post = page.post;

  return {
    '@type': 'BreadcrumbList',
    'itemListElement': [
      {
        '@type': 'ListItem',
        'position': 1,
        'name': BlogStrings.of(page.locale).homeTitle,
        'item': home,
      },
      if (post != null)
        {
          '@type': 'ListItem',
          'position': 2,
          'name': post.title,
          'item': page.canonicalUrl,
        },
    ],
  };
}
