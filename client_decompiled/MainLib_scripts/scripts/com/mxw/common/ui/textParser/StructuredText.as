package com.mxw.common.ui.textParser
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.PicTool;
   import com.mxw.common.tools.StringTool;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.events.TextEvent;
   import flash.geom.Rectangle;
   import flash.text.StyleSheet;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import flash.utils.Dictionary;
   
   public class StructuredText extends Sprite
   {
      
      public static const LEADING:int = 5;
      
      public static const GRAPHIC_SIZE:int = 40;
      
      public static const FONT_SIZE:int = 12;
      
      public static const COLOR_ITEM:String = "#color_00FF00";
      
      public static const COLOR_NPC:String = "#color_00FF00";
      
      public static const COLOR_MONSTER:String = "#color_00FF00";
      
      public static const COLOR_MAP:String = "#color_FCF49C";
      
      public static const COLOR_PLAYER_NAME:String = "#color_00B000";
      
      public static const COLOR_COUNT_ABSENCE:String = "#color_FF0000";
      
      public static const COLOR_COUNT_ENOUGH:String = "#color_00FF00";
      
      private var _html:String;
      
      private var iconLine:Dictionary = new Dictionary();
      
      private var icons:Array = new Array();
      
      private var _txt:TextField;
      
      public var willTriggerEvent:Boolean = true;
      
      public const GRAPHIC_FILL_CHAR:String = "               ";
      
      private var _graphicCanvas:Sprite;
      
      public var setFocusWhenOver:Boolean = false;
      
      private var isQuestTxt:Boolean = false;
      
      private var hoverLinkStart:int = -1;
      
      private var hoverLinkEnd:int = -1;
      
      private var hoverLinkUrl:String = "";
      
      private var hoverLinkFormat:TextFormat;
      
      public const ENTER_CHAR:String = "\n";
      
      public function StructuredText(param1:String, param2:Number, param3:Boolean = true, param4:Boolean = false, param5:Boolean = false)
      {
         super();
         if(!param1)
         {
            return;
         }
         if(param1.length > 600)
         {
            param1 = param1.substr(0,600);
         }
         this.isQuestTxt = param5;
         this._html = param1;
         this.willTriggerEvent = param3;
         this.setFocusWhenOver = param4;
         this.HandlerEnter();
         this.replaceItemCountColor();
         this.replaceMobCountColor();
         this.replacePlayerColorName();
         this.replaceNPCColorNames();
         this.replaceMapColorNames();
         this.replaceMobColorNames();
         this.replaceStuffColorNames();
         this.replacePlayerName();
         this.replaceNPCNames();
         this.replaceMapNames();
         this.replaceMobNames();
         this.replaceStuffNames();
         this.handleColor("#b","#k","#0000ff");
         this.handleColor("#r","#k","#FF0000");
         this.handleColor("#d","#k","#553388");
         this.handleColor("#g","#k","#00B000");
         this.handleOtherColor();
         this.handleBold();
         this.handleColor("#c","#","#FF9932");
         this.replaceUselessKs();
         if(param2 == 0)
         {
            return;
         }
         this.setGraphicCanvas();
         this.setTextField(this._html,param2);
         this.insertPics();
         this.handleLinks();
         this.setStyle();
         this._txt.height = this._txt.textHeight + 10;
         this._txt.width = this._txt.textWidth + 6;
         addEventListener(MouseEvent.ROLL_OVER,this.onRollOver);
         addEventListener(MouseEvent.ROLL_OUT,this.onRollOut);
         this._txt.addEventListener(MouseEvent.MOUSE_MOVE,this.onLinkMouseMove,false,0,true);
      }
      
      public static function getItemName(param1:int) : String
      {
         var _loc2_:String = null;
         return StringTool.getItemString(param1);
      }
      
      private function handleLinks() : void
      {
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         var _loc9_:Rectangle = null;
         var _loc10_:MovieClip = null;
         var _loc11_:int = 0;
         var _loc12_:Rectangle = null;
         var _loc1_:String = this._txt.htmlText;
         var _loc2_:Array = StringSearcher.getStartAndEndIndex(_loc1_,"#L[0-9]+#","(#l|\\n)");
         if(_loc2_ == null)
         {
            return;
         }
         _loc1_ = _loc2_[0];
         var _loc3_:String = "cvkvwihfow";
         var _loc4_:String = "cdfefdfeaadhfow";
         var _loc5_:* = int(_loc2_.length - 1);
         while(_loc5_ > 0)
         {
            _loc7_ = int(_loc2_[_loc5_].start);
            _loc8_ = int(_loc2_[_loc5_].end);
            _loc1_ = this.insert(_loc1_,_loc8_,"</a>" + _loc4_);
            _loc1_ = this.insert(_loc1_,_loc7_,_loc3_ + "<a href=\"event:" + this.getNumber(_loc2_[_loc5_].match) + "\">");
            this._txt.htmlText = _loc1_;
            _loc5_--;
         }
         while(-1 != (_loc6_ = this._txt.text.indexOf(_loc3_)))
         {
            _loc1_ = this._txt.htmlText;
            _loc9_ = this._txt.getCharBoundaries(_loc6_);
            _loc10_ = this.getIcon(_loc9_.x,_loc9_.y);
            this.icons.push(_loc10_);
            this._graphicCanvas.addChild(_loc10_);
            _loc1_ = _loc1_.replace(new RegExp(_loc3_,"i"),"  ");
            this._txt.htmlText = _loc1_;
            _loc11_ = this._txt.text.indexOf(_loc4_);
            _loc12_ = this._txt.getCharBoundaries(_loc11_);
            if(_loc12_)
            {
               this.iconLine[_loc10_] = {
                  "right":_loc12_.left,
                  "left":_loc9_.left
               };
            }
            else
            {
               this.iconLine[_loc10_] = {
                  "right":this._txt.getLineMetrics(this._txt.getLineIndexOfChar(_loc6_)).width,
                  "left":_loc9_.left
               };
            }
            _loc1_ = _loc1_.replace(new RegExp(_loc4_,"")," ");
            this._txt.htmlText = _loc1_;
         }
      }
      
      public function insertPics() : void
      {
         var _loc4_:int = 0;
         var _loc5_:MovieClip = null;
         var _loc6_:Rectangle = null;
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         var _loc1_:Object = new Object();
         var _loc2_:RegExp = new RegExp("(#(v|s)(\\w)+#)|(#f[a-zA-Z./0-9]+#)|((正在进行的任务)|(可以完成的任务)|(可以开始的任务))","i");
         var _loc3_:Object = _loc2_.exec(this._txt.text);
         while(_loc3_ != null)
         {
            _loc4_ = int(_loc3_.index);
            _loc5_ = this.getGraphicById(_loc3_[0]);
            this._txt.text = "";
            this._txt.htmlText = this._html;
            _loc6_ = this._txt.getCharBoundaries(_loc4_);
            _loc5_.x = _loc6_.x;
            _loc5_.y = _loc6_.y;
            this._graphicCanvas.addChild(_loc5_);
            if(_loc5_.x + _loc5_.width > this._txt.width)
            {
               if(_loc7_ < 1 || this._txt.text.charAt(_loc8_ - 1) == "\r")
               {
                  this._txt.replaceText(_loc4_,_loc4_,"\r");
                  _loc4_ += 1;
               }
               else
               {
                  this._txt.replaceText(_loc4_,_loc4_,"\r\r");
                  _loc4_ += 2;
               }
               _loc6_ = this._txt.getCharBoundaries(_loc4_);
               _loc5_.x = _loc6_.x;
               _loc5_.y = _loc6_.y;
            }
            _loc7_ = this._txt.getLineIndexOfChar(_loc4_);
            _loc8_ = this._txt.getLineOffset(_loc7_);
            if(_loc1_[_loc7_] == null)
            {
               if(_loc7_ < 1 || this._txt.text.charAt(_loc8_ - 1) == "\r")
               {
                  this._txt.replaceText(_loc8_,_loc8_,this.ENTER_CHAR);
               }
               else
               {
                  this._txt.replaceText(_loc8_,_loc8_,this.ENTER_CHAR + "\r");
               }
               _loc1_[_loc7_ + this.ENTER_CHAR.length] = 1;
            }
            else
            {
               _loc5_.y -= this.ENTER_CHAR.length * FONT_SIZE;
            }
            this._txt.htmlText = this._txt.htmlText.replace(_loc2_,this.GRAPHIC_FILL_CHAR);
            _loc3_ = _loc2_.exec(this._txt.text);
            this._html = this._txt.htmlText;
         }
      }
      
      public function getString() : String
      {
         return this._html;
      }
      
      private function replaceStuffNames() : void
      {
         var _loc2_:Object = null;
         var _loc4_:String = null;
         var _loc5_:String = null;
         var _loc6_:Array = null;
         var _loc7_:String = null;
         var _loc8_:String = null;
         var _loc9_:String = null;
         var _loc10_:String = null;
         var _loc11_:int = 0;
         var _loc12_:String = null;
         var _loc1_:RegExp = /#tc(\w)+-(\w)+-(\w)+#/i;
         while(null != (_loc2_ = _loc1_.exec(this._html)))
         {
            _loc5_ = _loc2_[0];
            _loc6_ = _loc5_.split("-");
            _loc7_ = this.getNumber(_loc6_[0]);
            _loc8_ = this.getNumber(_loc6_[1]);
            _loc9_ = this.getNumber(_loc6_[2]);
            _loc10_ = StringTool.getItemString(int(_loc7_));
            _loc10_ = "<a href=\'event:mob" + _loc8_ + "-" + _loc9_ + "\'>" + _loc10_ + "</a>";
            this._html = this._html.replace(_loc1_,COLOR_ITEM + _loc10_ + "#k");
         }
         _loc1_ = /#tc(\w)+-shop#/i;
         while(null != (_loc2_ = _loc1_.exec(this._html)))
         {
            _loc5_ = _loc2_[0];
            _loc11_ = _loc5_.indexOf("-");
            _loc7_ = this.getNumber(_loc5_.substring(0,_loc11_));
            _loc10_ = StringTool.getItemString(int(_loc7_));
            _loc10_ = "<a href=\'event:sch" + _loc7_ + "\'>" + _loc10_ + "</a>";
            this._html = this._html.replace(_loc1_,COLOR_ITEM + _loc10_ + "#k");
         }
         _loc1_ = /#tc(\w)+-(\w)+#/i;
         while(null != (_loc2_ = _loc1_.exec(this._html)))
         {
            _loc5_ = _loc2_[0];
            _loc11_ = _loc5_.indexOf("-");
            _loc7_ = this.getNumber(_loc5_.substring(0,_loc11_));
            _loc12_ = this.getNumber(_loc5_.substring(_loc11_ + 1));
            _loc10_ = StringTool.getItemString(int(_loc7_));
            _loc10_ = "<a href=\'event:npc" + _loc12_ + "\'>" + _loc10_ + "</a>";
            this._html = this._html.replace(_loc1_,COLOR_ITEM + _loc10_ + "#k");
         }
         var _loc3_:RegExp = /#t(\w)+#/i;
         while(null != (_loc2_ = _loc3_.exec(this._html)))
         {
            _loc4_ = this.getStuffName(_loc2_[0]);
            this._html = this._html.replace(_loc3_,COLOR_ITEM + _loc4_ + "#k");
         }
      }
      
      private function setTextField(param1:String, param2:Number) : void
      {
         this._txt = new TextField();
         this._txt.width = param2;
         this._txt.setTextFormat(new TextFormat(LangUtil.get("COMMON_FONT"),FONT_SIZE,null,null,null,null,null,null,null,null,null,null,LEADING));
         this.addChild(this._txt);
         this._txt.wordWrap = true;
         this._txt.multiline = true;
         this._txt.selectable = false;
         this._txt.htmlText = param1;
         this._txt.height = 1500;
         this._txt.addEventListener(TextEvent.LINK,this.__onClickLink);
      }
      
      private function replaceNPCColorNames() : void
      {
         var _loc2_:Object = null;
         var _loc3_:String = null;
         var _loc4_:String = null;
         var _loc1_:RegExp = /#pc(\w)+l#/i;
         while(null != (_loc2_ = _loc1_.exec(this._html)))
         {
            _loc4_ = _loc2_[0];
            _loc3_ = this.getNPCName(_loc4_);
            _loc3_ = "<a href=\'event:npc" + this.getNumber(_loc4_) + "\'>" + _loc3_ + "</a>";
            this._html = this._html.replace(_loc1_,COLOR_NPC + _loc3_ + "#k");
         }
         _loc1_ = /#pc(\w)+#/i;
         while(null != (_loc2_ = _loc1_.exec(this._html)))
         {
            _loc4_ = _loc2_[0];
            _loc3_ = this.getNPCName(_loc4_);
            this._html = this._html.replace(_loc1_,COLOR_NPC + _loc3_ + "#k");
         }
      }
      
      private function enterFrameHandler(param1:Event) : void
      {
         var _loc2_:MovieClip = null;
         var _loc3_:Rectangle = null;
         for each(_loc2_ in this.icons)
         {
            _loc3_ = _loc2_.getRect(this);
            if(this.mouseY > _loc3_.top && this.mouseY < _loc3_.bottom && this.mouseX > this.iconLine[_loc2_].left && this.mouseX < this.iconLine[_loc2_].right + 4)
            {
               _loc2_.gotoAndStop(1);
            }
            else
            {
               _loc2_.gotoAndStop(2);
            }
         }
      }
      
      public function get textWidth() : Number
      {
         return this._txt.textWidth;
      }
      
      private function handleColor(param1:String, param2:String, param3:String) : void
      {
         var _loc4_:Array = null;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         while(true)
         {
            _loc4_ = StringSearcher.getStartAndEndIndex2(this._html,param1,param2);
            if(_loc4_ == null)
            {
               break;
            }
            _loc5_ = int(_loc4_[1]);
            this._html = this.insert(this._html,_loc5_,"</FONT>");
            this._html = StringSearcher.deleteChars(this._html,_loc5_,new RegExp(param2,""));
            _loc6_ = int(_loc4_[0]);
            this._html = this.insert(this._html,_loc6_,"<FONT COLOR=\'" + param3 + "\'>");
            this._html = StringSearcher.deleteChars(this._html,_loc6_,new RegExp(param1,"i"));
         }
      }
      
      public function getHeight() : Number
      {
         return this.height;
      }
      
      private function setGraphicCanvas() : void
      {
         this._graphicCanvas = new Sprite();
         this.addChild(this._graphicCanvas);
      }
      
      private function replaceMapNames() : void
      {
         var _loc2_:Object = null;
         var _loc3_:String = null;
         var _loc4_:String = null;
         var _loc1_:RegExp = /#m(\w)+l#/i;
         while(null != (_loc2_ = _loc1_.exec(this._html)))
         {
            _loc4_ = _loc2_[0];
            _loc3_ = this.getMapName(_loc4_);
            _loc3_ = "<a href=\'event:map" + this.getNumber(_loc4_) + "\'>" + _loc3_ + "</a>";
            this._html = this._html.replace(_loc1_,_loc3_);
         }
         _loc1_ = /#m(\w)+#/i;
         while(null != (_loc2_ = _loc1_.exec(this._html)))
         {
            _loc4_ = _loc2_[0];
            _loc3_ = this.getMapName(_loc4_);
            this._html = this._html.replace(_loc1_,_loc3_);
         }
      }
      
      public function get isPlayerSpeaking() : Boolean
      {
         var _loc1_:String = this._txt.text;
         var _loc2_:int = _loc1_.indexOf(API.dataCenter.stats.name + "：");
         if(_loc2_ != -1)
         {
            return true;
         }
         return false;
      }
      
      private function __onClickLink(param1:TextEvent) : void
      {
         var _loc4_:TextLinkEvent = null;
         var _loc5_:TextLinkEvent = null;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         var _loc2_:String = param1.text.substr(0,3);
         var _loc3_:String = param1.text.substr(3);
         switch(_loc2_)
         {
            case "npc":
               if(this.willTriggerEvent)
               {
                  API.ui.qusetClickText(3,_loc3_);
               }
               break;
            case "map":
               if(this.willTriggerEvent)
               {
                  API.ui.qusetClickText(1,_loc3_);
               }
               break;
            case "mob":
               if(this.isQuestTxt)
               {
                  _loc5_ = new TextLinkEvent(TextLinkEvent.LINK);
                  _loc5_.text = param1.text;
                  this.dispatchEvent(_loc5_);
                  return;
               }
               if(this.willTriggerEvent)
               {
                  _loc6_ = _loc3_.indexOf("-");
                  _loc7_ = int(parseInt(_loc3_.substring(0,_loc6_)));
                  _loc8_ = int(parseInt(_loc3_.substring(_loc6_ + 1)));
                  API.ui.qusetClickText(2,_loc7_,_loc8_);
               }
               break;
            case "sch":
               if(this.willTriggerEvent)
               {
                  API.ui.content.setCashShopVisible();
               }
               break;
            default:
               _loc4_ = new TextLinkEvent(TextLinkEvent.LINK);
               _loc4_.text = param1.text;
               this.dispatchEvent(_loc4_);
         }
      }
      
      public function getGraphicById(param1:String) : MovieClip
      {
         if(param1.search("#v") > -1)
         {
            return this.getItemPicById(this.getNumber(param1));
         }
         if(param1.search("#s") > -1)
         {
            return this.getSkillPicById(this.getNumber(param1));
         }
         if(param1.search("#f") > -1)
         {
            return this.getUIPicById(param1);
         }
         if(param1.search(CN.QUEST_UNACCEPT_QUEST) > -1)
         {
            return InstanceManager.createInstance("Quest_CanStarted_Icon") as MovieClip;
         }
         if(param1.search(CN.QUEST_ACCEPTED_QUEST) > -1)
         {
            return InstanceManager.createInstance("Quest_Started_Icon") as MovieClip;
         }
         if(param1.search(CN.QUEST_FINISHED_QUEST) > -1)
         {
            return InstanceManager.createInstance("Quest_Completed_Icon") as MovieClip;
         }
         return null;
      }
      
      private function onRollOut(param1:MouseEvent) : void
      {
         removeEventListener(Event.ENTER_FRAME,this.enterFrameHandler);
         this.restoreHoveredLink();
         if(this.setFocusWhenOver)
         {
            API.resetFocus();
         }
      }
      
      private function getUIPicById(param1:String) : MovieClip
      {
         param1 = param1.substring(2,param1.length - 1);
         param1 = param1.replace(/(\.img)?\//g,"_");
         return InstanceManager.createInstance(param1) as MovieClip;
      }
      
      public function getItemPicById(param1:String) : MovieClip
      {
         return PicTool.getItemPic(parseInt(param1));
      }
      
      private function replaceNPCNames() : void
      {
         var _loc2_:Object = null;
         var _loc3_:String = null;
         var _loc4_:String = null;
         var _loc1_:RegExp = /#p(\w)+l#/i;
         while(null != (_loc2_ = _loc1_.exec(this._html)))
         {
            _loc4_ = _loc2_[0];
            _loc3_ = this.getNPCName(_loc4_);
            _loc3_ = "<a href=\'event:npc" + this.getNumber(_loc4_) + "\'>" + _loc3_ + "</a>";
            this._html = this._html.replace(_loc1_,_loc3_);
         }
         _loc1_ = /#p(\w)+#/i;
         while(null != (_loc2_ = _loc1_.exec(this._html)))
         {
            _loc4_ = _loc2_[0];
            _loc3_ = this.getNPCName(_loc4_);
            this._html = this._html.replace(_loc1_,_loc3_);
         }
      }
      
      private function getNumber(param1:String) : String
      {
         var _loc2_:RegExp = /(\d)+/i;
         var _loc3_:Array = param1.match(_loc2_);
         return _loc3_ ? _loc3_[0] : "";
      }
      
      private function insert(param1:String, param2:int, param3:String) : String
      {
         var _loc4_:String = param1.substr(0,param2);
         var _loc5_:String = param1.substr(param2);
         return _loc4_.concat(param3,_loc5_);
      }
      
      private function handleBold() : void
      {
         var _loc1_:Array = null;
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         while(true)
         {
            _loc1_ = StringSearcher.getStartAndEndIndex2(this._html,"#e","#k");
            if(_loc1_ == null)
            {
               break;
            }
            _loc2_ = int(_loc1_[1]);
            this._html = this.insert(this._html,_loc2_,"</b>");
            this._html = StringSearcher.deleteChars(this._html,_loc2_,/#k/);
            _loc3_ = int(_loc1_[0]);
            this._html = this.insert(this._html,_loc3_,"<b>");
            this._html = StringSearcher.deleteChars(this._html,_loc3_,/#e/i);
         }
      }
      
      private function HandlerEnter() : void
      {
         while(-1 != this._html.indexOf("\\r\\n"))
         {
            this._html = this._html.replace("\\r\\n","<br/>");
         }
         while(-1 != this._html.indexOf("\\n"))
         {
            this._html = this._html.replace("\\n","<br/>");
         }
         while(-1 != this._html.indexOf("\\r"))
         {
            this._html = this._html.replace("\\r","<br/>");
         }
      }
      
      public function getMapName(param1:String) : String
      {
         return StringTool.getMapString(parseInt(this.getNumber(param1)));
      }
      
      private function replaceMapColorNames() : void
      {
         var _loc2_:Object = null;
         var _loc3_:String = null;
         var _loc4_:String = null;
         var _loc1_:RegExp = /#mc(\w)+l#/i;
         while(null != (_loc2_ = _loc1_.exec(this._html)))
         {
            _loc4_ = _loc2_[0];
            _loc3_ = this.getMapName(_loc4_);
            _loc3_ = "<a href=\'event:map" + this.getNumber(_loc4_) + "\'>" + _loc3_ + "</a>";
            this._html = this._html.replace(_loc1_,COLOR_MAP + _loc3_ + "#k");
         }
         _loc1_ = /#mc(\w)+#/i;
         while(null != (_loc2_ = _loc1_.exec(this._html)))
         {
            _loc4_ = _loc2_[0];
            _loc3_ = this.getMapName(_loc4_);
            this._html = this._html.replace(_loc1_,COLOR_MAP + _loc3_ + "#k");
         }
      }
      
      public function getNPCName(param1:String) : String
      {
         return StringTool.getNpcString(parseInt(this.getNumber(param1)));
      }
      
      private function replacePlayerColorName() : void
      {
         var _loc2_:Object = null;
         var _loc3_:String = null;
         var _loc1_:RegExp = /#h0c#/i;
         while(null != (_loc2_ = _loc1_.exec(this._html)))
         {
            _loc3_ = API.dataCenter.stats.name;
            this._html = this._html.replace(_loc1_,COLOR_PLAYER_NAME + _loc3_ + "#k");
         }
      }
      
      private function replaceMobCountColor() : void
      {
         var _loc1_:RegExp = /#mcc/ig;
         this._html = this._html.replace(_loc1_,COLOR_COUNT_ABSENCE);
      }
      
      private function replaceUselessKs() : void
      {
         var _loc1_:RegExp = /#k/g;
         this._html = this._html.replace(_loc1_,"");
      }
      
      private function replaceStuffColorNames() : void
      {
         var _loc2_:Object = null;
         var _loc3_:String = null;
         var _loc1_:RegExp = /#tc(\w)+#/i;
         while(null != (_loc2_ = _loc1_.exec(this._html)))
         {
            _loc3_ = this.getStuffName(_loc2_[0]);
            this._html = this._html.replace(_loc1_,COLOR_ITEM + _loc3_ + "#k");
         }
      }
      
      private function replacePlayerName() : void
      {
         var _loc2_:Object = null;
         var _loc3_:String = null;
         var _loc1_:RegExp = /#h0#/i;
         while(null != (_loc2_ = _loc1_.exec(this._html)))
         {
            _loc3_ = API.dataCenter.stats.name;
            this._html = this._html.replace(_loc1_,_loc3_);
         }
      }
      
      public function getStuffName(param1:String) : String
      {
         return getItemName(parseInt(this.getNumber(param1))) || CN.ITEM_SEALED_BOOK;
      }
      
      private function replaceItemCountColor() : void
      {
         var _loc1_:RegExp = /#icc/ig;
         this._html = this._html.replace(_loc1_,COLOR_COUNT_ABSENCE);
      }
      
      public function getFillChars() : String
      {
         var _loc1_:int = Math.ceil(GRAPHIC_SIZE / 12);
         var _loc2_:String = "";
         var _loc3_:int = 0;
         while(_loc3_ < _loc1_)
         {
            _loc2_ += "*";
            _loc3_++;
         }
         return _loc2_;
      }
      
      public function get textfield() : TextField
      {
         return this._txt;
      }
      
      private function setStyle() : void
      {
         var _loc1_:String = this._txt.htmlText;
         var _loc2_:StyleSheet = new StyleSheet();
         _loc2_.setStyle("a:link",{"textDecoration":"underline"});
         _loc2_.setStyle("a:hover",{
            "textDecoration":"underline",
            "color":"#FF0000"
         });
         _loc2_.setStyle("a:active",{
            "textDecoration":"underline",
            "color":"#B19B50"
         });
         this._txt.styleSheet = _loc2_;
         this._txt.htmlText = _loc1_;
      }
      
      private function onLinkMouseMove(param1:MouseEvent) : void
      {
         var _loc1_:int = this._txt.getCharIndexAtPoint(this._txt.mouseX,this._txt.mouseY);
         var _loc2_:TextFormat = null;
         var _loc3_:String = "";
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:TextFormat = null;
         if(_loc1_ < 0)
         {
            this.restoreHoveredLink();
            return;
         }
         _loc2_ = this._txt.getTextFormat(_loc1_,_loc1_ + 1);
         _loc3_ = _loc2_.url == null ? "" : _loc2_.url;
         if(_loc3_.length == 0)
         {
            this.restoreHoveredLink();
            return;
         }
         if(_loc3_ == this.hoverLinkUrl && _loc1_ >= this.hoverLinkStart && _loc1_ < this.hoverLinkEnd)
         {
            return;
         }
         this.restoreHoveredLink();
         _loc4_ = _loc1_;
         while(_loc4_ > 0 && this._txt.getTextFormat(_loc4_ - 1,_loc4_).url == _loc3_)
         {
            _loc4_--;
         }
         _loc5_ = _loc1_ + 1;
         while(_loc5_ < this._txt.length && this._txt.getTextFormat(_loc5_,_loc5_ + 1).url == _loc3_)
         {
            _loc5_++;
         }
         this.hoverLinkStart = _loc4_;
         this.hoverLinkEnd = _loc5_;
         this.hoverLinkUrl = _loc3_;
         this.hoverLinkFormat = this._txt.getTextFormat(_loc4_,_loc5_);
         _loc6_ = this._txt.getTextFormat(_loc4_,_loc5_);
         _loc6_.color = 16711680;
         _loc6_.underline = true;
         try
         {
            this._txt.setTextFormat(_loc6_,_loc4_,_loc5_);
         }
         catch(error:Error)
         {
         }
      }
      
      private function restoreHoveredLink() : void
      {
         if(this.hoverLinkStart >= 0 && this.hoverLinkEnd > this.hoverLinkStart && this.hoverLinkFormat != null)
         {
            try
            {
               this._txt.setTextFormat(this.hoverLinkFormat,this.hoverLinkStart,this.hoverLinkEnd);
            }
            catch(error:Error)
            {
            }
         }
         this.hoverLinkStart = -1;
         this.hoverLinkEnd = -1;
         this.hoverLinkUrl = "";
         this.hoverLinkFormat = null;
      }
      
      private function replaceMobColorNames() : void
      {
         var _loc2_:Object = null;
         var _loc3_:String = null;
         var _loc4_:int = 0;
         var _loc5_:String = null;
         var _loc6_:String = null;
         var _loc7_:String = null;
         var _loc1_:RegExp = /#oc(\w)+-(\w)+#/i;
         while(null != (_loc2_ = _loc1_.exec(this._html)))
         {
            _loc3_ = _loc2_[0];
            _loc4_ = _loc3_.indexOf("-");
            _loc5_ = this.getNumber(_loc3_.substring(0,_loc4_));
            _loc6_ = this.getNumber(_loc3_.substring(_loc4_ + 1));
            _loc7_ = StringTool.getMobString(int(_loc5_));
            _loc7_ = "<a href=\'event:mob" + _loc5_ + "-" + _loc6_ + "\'>" + _loc7_ + "</a>";
            this._html = this._html.replace(_loc1_,COLOR_MONSTER + _loc7_ + "#k");
         }
         _loc1_ = /#oc(\w)+#/i;
         while(null != (_loc2_ = _loc1_.exec(this._html)))
         {
            _loc3_ = _loc2_[0];
            _loc7_ = StringTool.getMobString(int(this.getNumber(_loc3_)));
            this._html = this._html.replace(_loc1_,COLOR_MONSTER + _loc7_ + "#k");
         }
      }
      
      private function getIcon(param1:Number, param2:Number) : MovieClip
      {
         var _loc3_:MovieClip = InstanceManager.createInstance("SelectIcon") as MovieClip;
         _loc3_.x = param1;
         _loc3_.y = param2;
         return _loc3_;
      }
      
      private function onRollOver(param1:MouseEvent) : void
      {
         addEventListener(Event.ENTER_FRAME,this.enterFrameHandler);
         if(this.setFocusWhenOver)
         {
            API.resetFocus(this._txt);
         }
      }
      
      public function getSkillPicById(param1:String) : MovieClip
      {
         return PicTool.getSkillPic(parseInt(param1));
      }
      
      private function handleOtherColor() : void
      {
         var _loc2_:Object = null;
         var _loc5_:Array = null;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc1_:RegExp = /#color_[0-9a-fA-F]{6,6}/ig;
         var _loc3_:Array = [];
         while(null != (_loc2_ = _loc1_.exec(this._html)))
         {
            _loc3_.push(_loc2_[0].substr(7,6));
         }
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_.length)
         {
            _loc5_ = StringSearcher.getStartAndEndIndex2(this._html,"#color_" + _loc3_[_loc4_],"#k");
            if(_loc5_ == null)
            {
               return;
            }
            _loc6_ = int(_loc5_[1]);
            this._html = this.insert(this._html,_loc6_,"</FONT>");
            this._html = StringSearcher.deleteChars(this._html,_loc6_,/#k/);
            _loc7_ = int(_loc5_[0]);
            this._html = this.insert(this._html,_loc7_,"<FONT COLOR=\'#" + _loc3_[_loc4_] + "\'>");
            this._html = StringSearcher.deleteChars(this._html,_loc7_,new RegExp("#color_" + _loc3_[_loc4_],"i"));
            _loc4_++;
         }
      }
      
      private function replaceMobNames() : void
      {
         var _loc2_:Object = null;
         var _loc3_:String = null;
         var _loc4_:int = 0;
         var _loc5_:String = null;
         var _loc6_:String = null;
         var _loc7_:String = null;
         var _loc1_:RegExp = /#o(\w)+-(\w)+#/i;
         while(null != (_loc2_ = _loc1_.exec(this._html)))
         {
            _loc3_ = _loc2_[0];
            _loc4_ = _loc3_.indexOf("-");
            _loc5_ = this.getNumber(_loc3_.substring(0,_loc4_));
            _loc6_ = this.getNumber(_loc3_.substring(_loc4_ + 1));
            _loc7_ = StringTool.getMobString(int(_loc5_));
            _loc7_ = "<a href=\'event:mob" + _loc5_ + "-" + _loc6_ + "\'>" + _loc7_ + "</a>";
            this._html = this._html.replace(_loc1_,_loc7_);
         }
         _loc1_ = /#o(\w)+#/i;
         while(null != (_loc2_ = _loc1_.exec(this._html)))
         {
            _loc3_ = _loc2_[0];
            _loc7_ = StringTool.getMobString(int(this.getNumber(_loc3_)));
            this._html = this._html.replace(_loc1_,_loc7_);
         }
      }
   }
}

