use strict;
use warnings;

use lib 't/lib';

use Test2::V0;

use WQTest;

my $doc = <<'END';
<div>
    <?xml-stylesheet type="text/css" href="style.css"?>
    <p>stuff</p>
    <h1>alpha</h1>
        <p>aaa</p>
</div>
END

WQTest::test {
    my $class = shift;

    plan skip_all => "not working for $class"
        if $class eq 'Web::Query';

    my $pi = $class->new($doc)->find(\"//processing-instruction('xml-stylesheet')");

    # Since libxml2 2.14 the HTML parser follows the HTML5 tokenizer, which
    # turns processing instructions into (bogus) comments.
    if ( XML::LibXML::LIBXML_RUNTIME_VERSION() >= 21400 ) {
        is $pi->size, 0, 'libxml2 2.14+ does not keep processing instructions in HTML';
    }
    else {
        like $pi->as_html => qr/style.css/;
    }

}
