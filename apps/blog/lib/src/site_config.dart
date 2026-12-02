import 'package:blog/src/site/blog_locale.dart';

/// The one configuration file of the blog: everything a clone changes about
/// the site itself lives here, everything about its words lives in
/// `site/blog_strings.dart`, everything about its looks in `web/theme.css`.

/// The template placeholder name shown in the header brand, page titles,
/// structured data and share cards — no real branding.
/// `core/tooling/tooling`'s `rename` command rewrites this declaration along
/// with the rest of a cloned app's identity.
const String productName = 'Your Product';

/// The origin the blog is served from. Every canonical address, `hreflang`
/// alternate, sitemap entry, feed link and share-card address is built on it,
/// so moving the blog to another host is this one line. A template value
/// (`blog.` subdomain of the placeholder domain): replace it after cloning.
const String siteOrigin = 'https://blog.example.com';

/// The address of the main site (`apps/website`), linked from the header and
/// the footer. A template value: replace it after cloning.
const String mainSiteUrl = 'https://example.com/';

/// The languages the blog is written in. The first one is the default: it
/// lives unprefixed at `/`, every other one under `/<code>/`. Every language
/// needs a `content/<code>/` folder and an entry in `BlogStrings`.
const List<BlogLocale> siteLanguages = [BlogLocale.en, BlogLocale.de];

/// The front-matter field that pairs a post with its translations: posts of
/// two languages with the same value in it are each other's `hreflang`
/// alternate and get the language switch. A value may be used once per
/// language. A clone whose posts already share another field across
/// languages names it here (`translation` is the blog's own).
const String translationFrontMatterField = 'translation';

/// Whether a post page prints the list of its front-matter `sources` (under a
/// "Sources" heading). Turn it off for posts that carry their own sources
/// section in the body; `sources` stays accepted in the front matter.
const bool printFrontMatterSources = true;

/// Front-matter fields a post may carry that the blog accepts and ignores, so
/// a clone's own content pipeline can keep its fields in the same files. Any
/// other field outside the blog's own list fails the build.
const Set<String> ignoredFrontMatterFields = {};

/// The folder, relative to the package, that holds the posts
/// (`content/<code>/*.md`).
const String contentDirectory = 'content';
