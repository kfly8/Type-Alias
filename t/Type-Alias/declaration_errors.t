use strict;
use warnings;
use Test::More;
use Type::Alias ();

{
    package Retry;
    use Type::Alias -alias => ['Bad'];
    type Bad => \1;
}

for my $time (1, 2) {
    ok !eval { Retry::Bad(); 1 }, "call $time of a broken alias fails";
    like $@, qr/This reference is not supported/, '... with the reason';
}

{
    my @aliases = ('T');
    my @functions = ('F');
    package Placeholder;
    Type::Alias->import(-alias => \@aliases, -fun => \@functions);
    @aliases = @functions = ();
}

{
    package Named;
    my @aliases = ('T');
    Type::Alias->import(-alias => \@aliases);
    $aliases[0] = 'Other';
}

ok !eval { Named::T(); 1 }, 'an undefined alias fails';
like $@, qr/type alias 'T'/, '... naming the declared one';

{
    my $constraint = bless {}, '0';
    no warnings 'once';
    no strict 'refs';
    *{"0::check"} = sub { 1 };
    *{"0::get_message"} = sub { '' };
    is Type::Alias::to_type($constraint), $constraint, 'a constraint of the package 0';
}

done_testing;
