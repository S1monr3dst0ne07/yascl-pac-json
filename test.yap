
use "json/json.yap"

fn main()
{
	put json = Json::Parse(FS::Read("test.json"));
	put text = Json::Fmt(json);
	print("%s\n", [text]);
}


