
use "lib/dyn.yap"
use "lib/ht.yap"

fn Json::Fmt::Push(ctx, str)
{
	put len = Str::Len(str);

	auto Dyn ~ tmp;
	put tmp.Dyn::CONTAINER = str;
	put tmp.Dyn::CAPACITY  = len;
	put tmp.Dyn::SIZE      = len;

	Dyn::Merge(ctx, tmp);
}

fn Json::Fmt::Object(ctx, ht)
{
	Dyn::Push(ctx, '{');
	put it = HT::CopyIter(HT::MakeIter(ht));
	put flag_skip_pop = Bool::TRUE;
	lab loop;
		jump done ~ Bool::Not(HT::Next(it));

		Json::Fmt::String(ctx, it.HT::Iter::KEY);
		Dyn::Push(ctx, ':');
		Json::Fmt::Node(ctx, it.HT::Iter::VALUE);
		Dyn::Push(ctx, ',');
		put flag_skip_pop = Bool::FALSE;

		jump loop;
	lab done;

	jump skip_pop ~ flag_skip_pop;
		Dyn::Pop(ctx);
	lab skip_pop;
	
	Dyn::Push(ctx, '}');
	Chunk::Void(it);
}

fn Json::Fmt::Array(ctx, dyn)
{
	Json::Fmt::Push(ctx, "[");
	put flag_skip_pop = Bool::TRUE;
	put i = 0;
	lab loop;
		jump done ~ i == Dyn::Size(dyn);

		Json::Fmt::Node(ctx, Dyn::Ptr(dyn).i);
		Json::Fmt::Push(ctx, ",");
		put flag_skip_pop = Bool::FALSE;

		put i = i + 1;
		jump loop;
	lab done;

	jump skip_pop ~ flag_skip_pop;
		Dyn::Pop(ctx);
	lab skip_pop;
	
	Json::Fmt::Push(ctx, "]");
}

fn Json::Fmt::String(ctx, str)
{
	Dyn::Push(ctx, '"');
	Json::Fmt::Push(ctx, str);
	Dyn::Push(ctx, '"');
}

fn Json::Fmt::True (ctx) { Json::Fmt::Push(ctx, "true" ); }
fn Json::Fmt::False(ctx) { Json::Fmt::Push(ctx, "false"); }
fn Json::Fmt::Null (ctx) { Json::Fmt::Push(ctx, "null" ); }

fn Json::Fmt::Number(ctx, n)
{
	Json::Fmt::Push(ctx, Str::FromInt(n));
}



fn Json::Fmt::Node(ctx, node)
{
	put type = node.Json::Node::TYPE;
	put data = node.Json::Node::DATA;

	jump object ~ type == Json::Type::OBJECT;
	jump array  ~ type == Json::Type::ARRAY ;
	jump string ~ type == Json::Type::STRING;
	jump true   ~ type == Json::Type::TRUE  ;
	jump false  ~ type == Json::Type::FALSE ;
	jump null   ~ type == Json::Type::NULL  ;
	jump number ~ type == Json::Type::NUMBER;
	jump done;

	lab object; Json::Fmt::Object(ctx, data); jump done;
	lab array ; Json::Fmt::Array (ctx, data); jump done;
	lab string; Json::Fmt::String(ctx, data); jump done;
	lab true  ; Json::Fmt::True  (ctx      ); jump done;
	lab false ; Json::Fmt::False (ctx      ); jump done;
	lab null  ; Json::Fmt::Null  (ctx      ); jump done;
	lab number; Json::Fmt::Number(ctx, data); jump done;

	lab done;
}


fn Json::Fmt(node)
{
	put ctx = Dyn::Create();
	Json::Fmt::Node(ctx, node);
	Dyn::Push(ctx, '\0');

	put out = Str::Copy(Dyn::Ptr(ctx));
	Dyn::Void(ctx);
	return out;
}



