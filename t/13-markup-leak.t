#! perl

# set_markup must not keep the layout alive after the caller drops it.

use strict;
use Test::More tests => 3;
use Scalar::Util qw(weaken);

use Text::Layout::Testing;

my $layout = Text::Layout::Testing->new;
$layout->set_markup("The quick <span weight='bold'>brown</span> fox");
ok( scalar @{ $layout->_debug_text }, "Markup set" );

my $weak = $layout;
weaken($weak);
undef $layout;
ok( !defined $weak, "Layout freed after set_markup" );

# Bare "strikethrough" and "fallback" make the span handler call itself.
$layout = Text::Layout::Testing->new;
$layout->set_markup("<span strikethrough fallback>fox</span>");
my $bare = $layout->_debug_text;
$layout->set_markup("<span strikethrough=true fallback=true>fox</span>");
is_deeply( $bare, $layout->_debug_text, "Bare span attributes" );
