import incredibox.IncrediUtil;
import erick.ui.UIDropdown;
import erick.ui.UISlider;
import erick.ui.UIInputBox;
import erick.ui.UICheckbox;
import erick.ui.UIButton;
import erick.ui.UIUtil;
import sys.io.File;

var name:UIInputBox;
var author:UIInputBox;
var closeButton:UIButton;
var saveButton:UIButton;

var IncrediSave = IncrediUtil.save;
var meta = IncrediUtil.getMetadata();
var mixData:Dynamic = {}

function getArgs(?data:Dynamic)
	mixData = data.other ?? {};

var darkMode(get,never):Bool;
function get_darkMode()
	return (meta.lockDarkMode != null && meta.lockDarkMode == true) ? false : IncrediSave.data.darkMode;

function postCreate() {
	name = new UIInputBox(windowGroup.x + 10, windowGroup.y + 60, "", "Name", 450, 75);
	name.camera = subCam;
	add(name);
	
	author = new UIInputBox(name.x, name.y + 100, IncrediSave.data.defAuthor ?? "", "Author", 450, 75);
	author.camera = subCam;
	add(author);
	
	closeButton = new UIButton(windowGroup.x + 10, windowGroup.y + windowGroup.height - 60, "Close", () -> {
		close();
	}, 255, 75);
	closeButton.camera = subCam;
	add(closeButton);
	
	saveButton = new UIButton(closeButton.x + 265, closeButton.y, "Save", function() {
		if (name.value == "") return;
		mixData.name = name.value;
		if (mixData.author == "") mixData.author =  "";
		else mixData.author = IncrediSave.data.defAuthor = author.value;
		IncrediSave.flush();
		if (!FileSystem.exists("mods/"+Paths.mod+"/mixes/")) FileSystem.createDirectory("mods/"+Paths.mod+"/mixes/");
		File.saveContent("mods/"+Paths.mod+"/mixes/"+name.value+".json", Json.stringify(mixData, null, "\t"));
		end();
	}, 255, 75);
	saveButton.camera = subCam;
	add(saveButton);
	
}