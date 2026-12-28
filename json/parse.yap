
use "lib/dyn.yap"
use "lib/ht.yap"

seq Json::Parse::Ctx
{ SOURCE, INDEX }

fn Json::Parse::Step(ctx)
{
	put idx = ctx.Json::Parse::Ctx::INDEX    ;
	put ctx.Json::Parse::Ctx::INDEX = idx + 1;
	return idx + 1;
}

fn Json::Parse::PopRaw(ctx)
{
	put src = ctx.Json::Parse::Ctx::SOURCE;
	put idx = ctx.Json::Parse::Ctx::INDEX ;

	Json::Parse::Step(ctx);
	return src.idx;
}

fn Json::Parse::WhiteSpace(ctx)
{
	put src = ctx.Json::Parse::Ctx::SOURCE;
	put idx = ctx.Json::Parse::Ctx::INDEX ;
	
	lab loop;
		put char = src.idx;
		jump done ~ 
			(char != ' ' ) &
			(char != '\t') &
			(char != '\n') &
			(char != '\r') ;

		put idx = Json::Parse::Step(ctx);
		jump loop;
	lab done;
}

fn Json::Parse::Peek(ctx)
{
	Json::Parse::WhiteSpace(ctx);
	put src = ctx.Json::Parse::Ctx::SOURCE;
	put idx = ctx.Json::Parse::Ctx::INDEX ;

	return src.idx;
}
fn Json::Parse::Pop(ctx)
{
	put char = Json::Parse::Peek(ctx);
	Json::Parse::Step(ctx);
	return char;
}


fn Json::Parse::RawString(ctx)
{
	put buffer = Dyn::Create();

	Json::Parse::Pop(ctx);
	lab loop;
		put char = Json::Parse::PopRaw(ctx);
		jump done ~ char == '"';
		Dyn::Push(buffer, char);
		jump loop;
	lab done;
	Dyn::Push(buffer, '\0');

	put out = Str::Copy(Dyn::Ptr(buffer));
	Dyn::Void(buffer);
	return out;
}

fn Json::Parse::Object(ctx)
{
	put node = Chunk::New(Json::Node);
	put node.Json::Node::TYPE = Json::Type::OBJECT;
	put node.Json::Node::DATA = HT::Create();

	Json::Parse::Pop(ctx);
	lab loop;
		jump done ~ Json::Parse::Peek(ctx) == '}';

		put key   = Json::Parse::RawString(ctx);
		Json::Parse::Pop(ctx);
		put value = Json::Parse::Node(ctx);
		HT::Set(node.Json::Node::DATA, key, value);

		jump no_comma ~ Json::Parse::Peek(ctx) != ',';
			Json::Parse::Pop(ctx);
		lab no_comma;

		jump loop;
	lab done;

	Json::Parse::Pop(ctx);
	return node;
}

fn Json::Parse::Array(ctx)
{
	put node = Chunk::New(Json::Node);
	put node.Json::Node::TYPE = Json::Type::ARRAY;
	put node.Json::Node::DATA = Dyn::Create();

	Json::Parse::Pop(ctx);
	lab loop;
		jump done ~ Json::Parse::Peek(ctx) == ']';

		put subnode = Json::Parse::Node(ctx);
		Dyn::Push(node.Json::Node::DATA, subnode);

		jump no_comma ~ Json::Parse::Peek(ctx) != ',';
			Json::Parse::Pop(ctx);
		lab no_comma;

		jump loop;
	lab done;

	Json::Parse::Pop(ctx);
	return node;
}

fn Json::Parse::String(ctx)
{
	put str = Json::Parse::RawString(ctx);

	put node = Chunk::New(Json::Node);
	put node.Json::Node::DATA = str;
	put node.Json::Node::TYPE = Json::Type::STRING;
	return node;
}

fn Json::Parse::True(ctx)
{
	put node = Chunk::New(Json::Node);
	put node.Json::Node::TYPE = Json::Type::TRUE;
	put node.Json::Node::DATA = Bool::TRUE;
	return node;
}
fn Json::Parse::False(ctx)
{
	put node = Chunk::New(Json::Node);
	put node.Json::Node::TYPE = Json::Type::FALSE;
	put node.Json::Node::DATA = Bool::FALSE;
	return node;
}
fn Json::Parse::Null(ctx)
{
	put node = Chunk::New(Json::Node);
	put node.Json::Node::TYPE = Json::Type::NULL;
	put node.Json::Node::DATA = Mem::NULL;
	return node;
}

fn Json::Parse::Number(ctx)
{
	put x = 0;
	lab loop;
		put char = Json::Parse::Pop(ctx);
		put x = (x * 10) + (char - '0');
	jump loop ~ Str::IsDigit(Json::Parse::Peek(ctx));

	put node = Chunk::New(Json::Node);
	put node.Json::Node::TYPE = Json::Type::NUMBER;
	put node.Json::Node::DATA = x;

	return node;
}


fn Json::Parse::Node(ctx)
{
	put char = Json::Parse::Peek(ctx);

	jump object ~ char == '{'       ;
	jump array  ~ char == '['       ;
	jump string ~ char == '"'       ;
	jump true   ~ char == 't'       ;
	jump false  ~ char == 'f'       ;
	jump null   ~ char == 'n'       ;
	jump number ~ Str::IsDigit(char);
	// TODO: handle fallthrough

	lab object; return Json::Parse::Object(ctx);
	lab array ; return Json::Parse::Array (ctx);
	lab string; return Json::Parse::String(ctx);
	lab true  ; return Json::Parse::True  (ctx);
	lab false ; return Json::Parse::False (ctx);
	lab null  ; return Json::Parse::Null  (ctx);
	lab number; return Json::Parse::Number(ctx);
}


fn Json::Parse(src)
{
	auto Json::Parse::Ctx ~ ctx;
	put ctx.Json::Parse::Ctx::SOURCE = src;
	put ctx.Json::Parse::Ctx::INDEX  = 0;
	return Json::Parse::Node(ctx);
}


