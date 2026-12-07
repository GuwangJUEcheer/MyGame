package com.mxw.common.tools
{
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.display.ByteArrayImage;
   import com.mxw.common.gameCommon.display.MCFromDatDefine;
   import com.mxw.common.gameCommon.managers.DatManager;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.gameCommon.utils.Util;
   import com.mxw.common.ui.ItemPic;
   import com.mxw.data.attribute.SubAttrType;
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.display.DisplayObject;
   import flash.display.Graphics;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.system.ApplicationDomain;
   
   public class PicTool
   {
      
      public static const ICON:String = "icon";
      
      public static const ICON_MOUSE_OVER:String = "iconMouseOver";
      
      public static const ICON_DISABLED:String = "iconDisabled";
      
      public static const ICON_RAW:String = "iconRaw";
      
      public static const ICON_ADVANCE:String = "iconAdvance";
      
      public static const ICON_DROPUP:String = "iconDropUp";
      
      public function PicTool()
      {
         super();
      }
      
      public static function getGuildMarkPic(param1:int, param2:int) : MovieClip
      {
         var _loc3_:String = "GuildMark_" + Util.lpad(param1,8);
         var _loc4_:String = _loc3_ + "_" + param2;
         var _loc5_:ByteArrayImage = new ByteArrayImage();
         _loc5_.data = {
            "swfName":_loc3_,
            "className":_loc4_
         };
         return _loc5_;
      }
      
      public static function getMonsterObject(param1:int) : Object
      {
         var _loc3_:Object = null;
         var _loc4_:Object = null;
         var _loc5_:Object = null;
         var _loc2_:Object = ImgUtil.getImg(ImgType.Mob,param1);
         if(_loc2_ == null)
         {
            DatManager.getInstance().loadDat(ImgType.Mob + "_" + lpad(param1,7));
            return null;
         }
         if(Boolean(_loc2_) && Boolean(_loc2_.info) && Boolean(_loc2_.info.petLink))
         {
            _loc3_ = ImgUtil.getImg(ImgType.Pet,_loc2_.info.petLink);
            if(_loc3_.hasOwnProperty("stand0"))
            {
               _loc2_["stand"] = _loc3_["stand0"];
            }
            if(_loc3_.hasOwnProperty("move"))
            {
               _loc2_["move"] = _loc3_["move"];
            }
            _loc2_.info.portrait = ObjectAccessor.getFromObject(_loc3_,["info","portrait"]);
         }
         else if(Boolean(_loc2_) && Boolean(_loc2_.info) && Boolean(_loc2_.info.link))
         {
            _loc4_ = _loc2_;
            _loc5_ = ImgUtil.getImg(ImgType.Mob,_loc2_.info.link);
            if(_loc5_ == null)
            {
               DatManager.getInstance().loadDat(ImgType.Mob + "_" + lpad(_loc2_.info.link,7));
               return null;
            }
            _loc2_ = Util.deepCloneObject(_loc5_);
            _loc2_.info = _loc4_.info;
            if(_loc5_.info != null && _loc5_.info.portrait != null)
            {
               _loc2_.info.portrait = _loc5_.info.portrait;
            }
         }
         return _loc2_;
      }
      
      public static function getMobPortrait(param1:int) : Sprite
      {
         var _loc2_:Sprite = new Sprite();
         _loc2_.graphics.clear();
         _loc2_.graphics.beginFill(16711680);
         _loc2_.graphics.drawRect(0,0,20,20);
         _loc2_.graphics.endFill();
         return _loc2_;
      }
      
      public static function getJieYinIcon(param1:int) : MovieClip
      {
         var _loc2_:ByteArrayImage = new ByteArrayImage();
         var _loc3_:Object = ImgUtil.getImg(ImgType.Buff,"JieYin");
         _loc2_.data = ObjectAccessor.getFromObject(_loc3_,[param1,"icon","value"]);
         _loc2_.origin = ObjectAccessor.getFromObject(_loc3_,[param1,"icon","origin"]);
         return _loc2_;
      }
      
      public static function getPetObject(param1:int) : Object
      {
         var _loc2_:Object = ImgUtil.getImg(ImgType.Pet,param1);
         var _loc3_:String = null;
         var _loc4_:String = null;
         if(_loc2_ == null)
         {
            _loc3_ = ImgType.Pet + "_" + lpad(param1,7);
            _loc4_ = ImgType.Pet + "_" + lpad(param1,8);
            DatManager.getInstance().loadDat(_loc3_);
            if(_loc4_ != _loc3_)
            {
               DatManager.getInstance().loadDat(_loc4_);
            }
         }
         return _loc2_;
      }
      
      public static function getPetSkillPic(param1:int, param2:String = "icon") : MovieClip
      {
         var _loc3_:Object = ImgUtil.getImg(ImgType.Skill,"PetSkill");
         var _loc4_:Object = _loc3_[param1];
         var _loc5_:* = ObjectAccessor.getFromObject(_loc4_,[param2,"value"]);
         var _loc6_:ByteArrayImage = new ByteArrayImage();
         _loc6_.data = _loc5_;
         var _loc7_:MovieClip = new MovieClip();
         var _loc8_:Graphics = _loc7_.graphics;
         _loc8_.clear();
         _loc8_.beginFill(0,0);
         _loc8_.drawRect(0,0,42,42);
         _loc8_.endFill();
         _loc7_.addChild(_loc6_);
         return _loc7_;
      }
      
      public static function getCopyObject(param1:int) : Object
      {
         var _loc2_:Object = ImgUtil.getImg(ImgType.Copy,"copys");
         return ObjectAccessor.getFromObject(_loc2_,lpad(param1,3));
      }
      
      public static function getMapObject(param1:int) : Object
      {
         var _loc3_:int = 0;
         var _loc4_:Object = null;
         var _loc5_:* = undefined;
         var _loc6_:int = param1 == 100030001 ? 100030000 : param1;
         var _loc2_:Object = ImgUtil.getImg(ImgType.Map,_loc6_);
         if(ObjectAccessor.getFromObject(_loc2_,["info","link"]))
         {
            _loc3_ = ObjectAccessor.getFromObject(_loc2_,["info","link"]);
            _loc4_ = Util.deepCloneObject(ImgUtil.getImg(ImgType.Map,_loc3_));
            for(_loc5_ in _loc2_.info)
            {
               _loc4_.info[_loc5_] = _loc2_.info[_loc5_];
            }
            _loc2_ = _loc4_;
         }
         return _loc2_;
      }
      
      public static function getPaiHangIcon(param1:int) : MovieClip
      {
         var _loc4_:MCFromDatDefine = null;
         var _loc2_:Object = ImgUtil.getImg(ImgType.Etc,"PaiHangBang");
         var _loc3_:String = ObjectAccessor.getFromObject(_loc2_,[param1 + "","iconLink"]);
         if(_loc3_)
         {
            _loc4_ = new MCFromDatDefine(_loc3_);
            _loc4_.autoTick = false;
            return _loc4_;
         }
         return null;
      }
      
      public static function getCopyFullNameFromId(param1:int) : String
      {
         var _loc2_:Object = getCopyObject(param1);
         var _loc3_:Object = getCopySetInfo(_loc2_.setid);
         return _loc3_.name + "(" + _loc2_.title + ")";
      }
      
      public static function getQuestObject(param1:int) : Object
      {
         var _loc2_:Object = ImgUtil.getImg(ImgType.Quest,param1);
         if(_loc2_ == null)
         {
            DatManager.getInstance().loadDat(ImgType.Quest + "_" + param1);
            return null;
         }
         return _loc2_;
      }
      
      public static function getMiniMapClassName(param1:int) : String
      {
         var _loc2_:String = ImgUtil.lpad(param1,9);
         var _loc3_:String = _loc2_.charAt(0);
         var _loc4_:Object = ImgUtil.getImg("Map" + _loc3_,_loc2_);
         var _loc5_:Object = ObjectAccessor.getFromObject(_loc4_,"miniMap");
         return _loc5_.canvas.value.className;
      }
      
      public static function getPetSkills(param1:int) : Array
      {
         var _loc4_:* = undefined;
         var _loc2_:Array = [];
         var _loc3_:Object = getPetObject(param1);
         for(_loc4_ in _loc3_.skills)
         {
            if(_loc4_ != "default")
            {
               _loc2_.push(_loc3_.skills[_loc4_].skillid);
            }
         }
         return _loc2_;
      }
      
      public static function getMiniMapUrl(param1:int) : String
      {
         var _loc2_:String = ImgUtil.lpad(param1,9);
         var _loc3_:String = _loc2_.charAt(0);
         var _loc4_:Object = ImgUtil.getImg("Map" + _loc3_,_loc2_);
         var _loc5_:Object = ObjectAccessor.getFromObject(_loc4_,"miniMap");
         var _loc6_:String = _loc5_.canvas.value.swfName;
         return ImgUtil.getFullSwfName(_loc6_);
      }
      
      public static function getWangBossPic(param1:int) : MovieClip
      {
         var _loc4_:ByteArrayImage = null;
         var _loc2_:Object = ImgUtil.getImg(ImgType.Etc,"effects");
         var _loc3_:Object = ObjectAccessor.getFromObject(_loc2_,["wangBossPic",param1 + ""]);
         if(_loc3_)
         {
            _loc4_ = new ByteArrayImage();
            _loc4_.data = ObjectAccessor.getFromObject(_loc3_,"value");
            _loc4_.origin = ObjectAccessor.getFromObject(_loc3_,"origin");
            return _loc4_;
         }
         return new MovieClip();
      }
      
      public static function getRenShuJingJieIcon(param1:int) : MovieClip
      {
         param1 = Math.max(0,Math.min(param1,6));
         var _loc2_:MCFromDatDefine = new MCFromDatDefine("Effect_RenShuJingJie_" + param1);
         _loc2_.autoTick = false;
         return _loc2_;
      }
      
      public static function getChengJIuPicFromNodeData(param1:Object) : MovieClip
      {
         var _loc4_:* = undefined;
         var _loc2_:MovieClip = new MovieClip();
         var _loc3_:Graphics = _loc2_.graphics;
         _loc3_.clear();
         _loc3_.beginFill(0,0);
         _loc3_.drawRect(0,0,44,44);
         _loc3_.endFill();
         if(param1 == null)
         {
            return _loc2_;
         }
         _loc4_ = new ByteArrayImage();
         var _loc5_:* = ObjectAccessor.getFromObject(param1,[ICON,"value"]);
         _loc4_.data = _loc5_;
         _loc4_.origin = ObjectAccessor.getFromObject(param1,[ICON,"origin"]);
         _loc2_.addChild(_loc4_ as DisplayObject);
         _loc4_.x = 22;
         _loc4_.y = 22;
         return _loc2_;
      }
      
      public static function lpad(param1:int, param2:int, param3:String = "0") : String
      {
         var _loc4_:String = String(param1);
         var _loc5_:int = _loc4_.length;
         if(_loc5_ < param2)
         {
            _loc4_ = new Array(param2 - _loc5_ + 1).join(param3) + _loc4_;
         }
         return _loc4_;
      }
      
      public static function getItemObject(param1:int) : Object
      {
         var _loc2_:String = ItemType.getDatNameFromId(param1);
         var _loc3_:Object = ImgUtil.getImg(_loc2_,param1 + "");
         if(_loc3_ == null)
         {
            DatManager.getInstance().loadDat("Item_" + _loc2_);
            return null;
         }
         return _loc3_;
      }
      
      public static function getPicFromLibClass(param1:String) : Bitmap
      {
         var _loc2_:Class = null;
         var _loc3_:BitmapData = null;
         var _loc4_:Bitmap = null;
         if(ApplicationDomain.currentDomain.hasDefinition(param1))
         {
            _loc2_ = ApplicationDomain.currentDomain.getDefinition(param1) as Class;
            _loc3_ = new _loc2_(0,0) as BitmapData;
            return new Bitmap(_loc3_);
         }
         return null;
      }
      
      public static function getBlankMC(param1:int, param2:int, param3:uint = 0, param4:Number = 0) : MovieClip
      {
         var _loc5_:MovieClip = new MovieClip();
         var _loc6_:Graphics = _loc5_.graphics;
         _loc6_.clear();
         _loc6_.beginFill(param3,param4);
         _loc6_.drawRect(0,0,param1,param2);
         _loc6_.endFill();
         return _loc5_;
      }
      
      public static function getPaiHang3V3Icon(param1:int) : MovieClip
      {
         var _loc4_:MCFromDatDefine = null;
         var _loc2_:Object = ImgUtil.getImg(ImgType.Etc,"PaiHangBang_Hide");
         var _loc3_:String = ObjectAccessor.getFromObject(_loc2_,[param1 + "","iconLink"]);
         if(_loc3_)
         {
            _loc4_ = new MCFromDatDefine(_loc3_);
            _loc4_.autoTick = false;
            return _loc4_;
         }
         return null;
      }
      
      public static function getSkillObject(param1:int) : Object
      {
         var _loc2_:String = ImgUtil.getSkillSetId(param1);
         var _loc3_:Object = ImgUtil.getImg(ImgType.Skill,_loc2_);
         return ObjectAccessor.getFromObject(_loc3_,["skill",ImgUtil.getSkillNumName(param1)]);
      }
      
      public static function getAllCopyId() : Array
      {
         var idcopy:* = undefined;
         var ary:Array = [];
         var copys:Object = ImgUtil.getImg(ImgType.Copy,"copys");
         for(idcopy in copys)
         {
            try
            {
               ary.push(parseInt(idcopy));
            }
            catch(error:Error)
            {
            }
         }
         return ary;
      }
      
      public static function getXieLunYanIcon(param1:int) : MovieClip
      {
         var _loc2_:ByteArrayImage = new ByteArrayImage();
         var _loc3_:Object = ImgUtil.getImg(ImgType.UIBmp,"Tongshu");
         _loc2_.data = ObjectAccessor.getFromObject(_loc3_,["eye" + param1,"value"]);
         _loc2_.origin = ObjectAccessor.getFromObject(_loc3_,["eye" + param1,"origin"]);
         return _loc2_;
      }
      
      public static function getMesoPic(param1:int, param2:Boolean = false) : ItemPic
      {
         if(param1 <= 1000)
         {
            var _loc3_:int = 90000001;
         }
         else
         {
            _loc3_ = 90000002;
         }
         return new ItemPic(ItemPic.TYPE_MESO,_loc3_,ICON_RAW);
      }
      
      public static function getItemPic(param1:int, param2:String = "icon") : ItemPic
      {
         return new ItemPic(ItemPic.TYPE_ITEM,param1,param2);
      }
      
      public static function getShenQiDropUpPic(param1:int) : ItemPic
      {
         return new ItemPic(ItemPic.TYPE_SHENQI,param1,ICON_DROPUP);
      }
      
      public static function getCopySetInfo(param1:int) : Object
      {
         var _loc2_:Object = ImgUtil.getImg(ImgType.Copy,"copysets");
         return ObjectAccessor.getFromObject(_loc2_,lpad(param1,3));
      }
      
      public static function getSkillBookPic(param1:*, param2:String = "icon") : MovieClip
      {
         var _loc3_:String = null;
         if(param1 is String)
         {
            _loc3_ = param1;
         }
         else if(param1 is int)
         {
            _loc3_ = ImgUtil.getSkillBookNumNameFromJobId(param1);
         }
         var _loc4_:Object = ImgUtil.getImg(ImgType.Skill,_loc3_);
         var _loc5_:* = ObjectAccessor.getFromObject(_loc4_,["info","icon","value"]);
         var _loc6_:ByteArrayImage = new ByteArrayImage();
         _loc6_.data = _loc5_;
         return _loc6_;
      }
      
      public static function getNPCObject(param1:int) : Object
      {
         var _loc2_:Object = ImgUtil.getImg(ImgType.Npc,param1);
         if(_loc2_ == null)
         {
            DatManager.getInstance().loadDat(ImgType.Npc + "_" + lpad(param1,8));
            return null;
         }
         return _loc2_;
      }
      
      public static function getMiniMap(param1:int) : Object
      {
         var _loc7_:ByteArrayImage = null;
         var _loc2_:String = ImgUtil.lpad(param1,9);
         var _loc3_:String = _loc2_.charAt(0);
         var _loc4_:Object = ImgUtil.getImg("Map" + _loc3_,_loc2_);
         if(ObjectAccessor.getFromObject(_loc4_,["info","hideMinimap"]) == 1)
         {
            return null;
         }
         var _loc5_:Object = ObjectAccessor.getFromObject(_loc4_,"miniMap");
         var _loc6_:Object = new Object();
         if(null != _loc5_)
         {
            if(_loc5_.hasOwnProperty("canvas"))
            {
               _loc7_ = new ByteArrayImage(null,true);
               _loc7_.data = _loc5_.canvas.value;
               _loc6_.image = _loc7_;
            }
            _loc6_.id = param1;
            _loc6_.name = StringTool.getMapString(param1);
            _loc6_.zoneName = "";
            _loc6_.width = _loc5_.width;
            _loc6_.height = _loc5_.height;
            _loc6_.centerX = _loc5_.centerX;
            _loc6_.centerY = _loc5_.centerY;
            _loc6_.scale = _loc5_.scale || 8;
            _loc6_.hideMob = _loc5_.hideMob || 0;
            return _loc6_;
         }
         return null;
      }
      
      public static function getSingleHealBuffIcon() : MovieClip
      {
         var _loc1_:Object = ImgUtil.getImg(ImgType.Buff,"Heal");
         _loc1_ = ObjectAccessor.getFromObject(_loc1_,"0");
         var _loc2_:ByteArrayImage = new ByteArrayImage();
         _loc2_.data = ObjectAccessor.getFromObject(_loc1_,["icon","value"]);
         var _loc3_:MovieClip = new MovieClip();
         var _loc4_:Graphics = _loc3_.graphics;
         _loc4_.clear();
         _loc4_.beginFill(0,0);
         _loc4_.drawRect(0,0,40,40);
         _loc4_.endFill();
         _loc3_.addChild(_loc2_);
         return _loc3_;
      }
      
      public static function getJiaHuiPic(param1:int) : MovieClip
      {
         var _loc6_:ByteArrayImage = null;
         var _loc2_:Object = ImgUtil.getImg(ImgType.BangHui,"flagStyle");
         var _loc3_:Object = ObjectAccessor.getFromObject(_loc2_,[param1 + "","icon"]);
         var _loc4_:MovieClip = new MovieClip();
         var _loc5_:Graphics = _loc4_.graphics;
         _loc5_.clear();
         _loc5_.beginFill(0,0);
         _loc5_.drawRect(0,0,34,34);
         _loc5_.endFill();
         if(_loc3_ != null)
         {
            _loc6_ = new ByteArrayImage();
            _loc6_.data = ObjectAccessor.getFromObject(_loc3_,"value");
            if(_loc6_.displayContent.bitmapData)
            {
               tintJiaHuiPicWhiteToGold(_loc6_);
            }
            else
            {
               _loc6_.addEventListener(Event.COMPLETE,onJiaHuiPicLoaded,false,0,true);
            }
            _loc4_.addChild(_loc6_);
         }
         return _loc4_;
      }
      
      private static function tintJiaHuiPicWhiteToGold(param1:ByteArrayImage) : void
      {
         var _loc2_:BitmapData = null;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc8_:uint = 0;
         if(param1 && param1.displayContent && param1.displayContent.bitmapData)
         {
            _loc2_ = param1.displayContent.bitmapData.clone();
            _loc3_ = _loc2_.width;
            _loc4_ = _loc2_.height;
            _loc7_ = 0;
            while(_loc7_ < _loc4_)
            {
               _loc6_ = 0;
               while(_loc6_ < _loc3_)
               {
                  _loc8_ = _loc2_.getPixel32(_loc6_,_loc7_);
                  if((_loc8_ & 0xFFFFFF) >= 14737632)
                  {
                     _loc2_.setPixel32(_loc6_,_loc7_,_loc8_ & 0xFF000000 | 0xFFFF8C00);
                  }
                  _loc6_++;
               }
               _loc7_++;
            }
            param1.displayContent.bitmapData = _loc2_;
         }
      }
      
      private static function onJiaHuiPicLoaded(param1:Event) : void
      {
         var _loc2_:ByteArrayImage = param1.currentTarget as ByteArrayImage;
         tintJiaHuiPicWhiteToGold(_loc2_);
      }
      
      public static function getDoubleHealBuffIcon() : MovieClip
      {
         var _loc1_:Object = ImgUtil.getImg(ImgType.Buff,"Heal");
         _loc1_ = ObjectAccessor.getFromObject(_loc1_,"1");
         var _loc2_:ByteArrayImage = new ByteArrayImage();
         _loc2_.data = ObjectAccessor.getFromObject(_loc1_,["icon","value"]);
         var _loc3_:MovieClip = new MovieClip();
         var _loc4_:Graphics = _loc3_.graphics;
         _loc4_.clear();
         _loc4_.beginFill(0,0);
         _loc4_.drawRect(0,0,40,40);
         _loc4_.endFill();
         _loc3_.addChild(_loc2_);
         return _loc3_;
      }
      
      public static function getNpcPortrait(param1:int) : Sprite
      {
         var _loc2_:Sprite = new Sprite();
         _loc2_.graphics.clear();
         _loc2_.graphics.beginFill(16711680);
         _loc2_.graphics.drawRect(0,0,20,20);
         _loc2_.graphics.endFill();
         return _loc2_;
      }
      
      public static function getSkillPic(param1:int, param2:String = "icon") : MovieClip
      {
         var _loc3_:String = ImgUtil.getSkillSetId(param1);
         var _loc4_:Object = ImgUtil.getImg(ImgType.Skill,_loc3_);
         var _loc5_:* = ObjectAccessor.getFromObject(_loc4_,["skill",ImgUtil.getSkillNumName(param1),param2,"value"]);
         var _loc6_:ByteArrayImage = new ByteArrayImage();
         _loc6_.data = _loc5_;
         var _loc7_:MovieClip = new MovieClip();
         var _loc8_:Graphics = _loc7_.graphics;
         _loc8_.clear();
         _loc8_.beginFill(0,0);
         _loc8_.drawRect(0,0,40,40);
         _loc8_.endFill();
         _loc7_.addChild(_loc6_);
         return _loc7_;
      }
      
      public static function getChengJiuPicFromIndex(param1:int, param2:int) : MovieClip
      {
         var _loc3_:Object = StringTool.getChengJiuObj(param1,param2);
         return getChengJIuPicFromNodeData(_loc3_);
      }
      
      public static function getEliteMobIcon(param1:int) : MovieClip
      {
         var _loc3_:MCFromDatDefine = null;
         var _loc2_:String = null;
         switch(param1)
         {
            case SubAttrType.ATK:
               _loc2_ = "Effect_EliteMob_Atk";
               break;
            case SubAttrType.BSK:
               _loc2_ = "Effect_EliteMob_Bsk";
               break;
            case SubAttrType.DEF:
               _loc2_ = "Effect_EliteMob_Def";
               break;
            case SubAttrType.AVD:
               _loc2_ = "Effect_EliteMob_Avd";
               break;
            case SubAttrType.MAXHP:
               _loc2_ = "Effect_EliteMob_Hp";
               break;
            case SubAttrType.MONEY:
               _loc2_ = "Effect_EliteMob_Money";
               break;
            case SubAttrType.FIX_ATK_RATE:
               _loc2_ = "Effect_EliteMob_Violent";
         }
         if(_loc2_ != null)
         {
            _loc3_ = new MCFromDatDefine(_loc2_);
            _loc3_.autoTick = false;
            return _loc3_;
         }
         return null;
      }
      
      public static function getAllCopySetId() : Array
      {
         var idcopyset:* = undefined;
         var ary:Array = [];
         var copysests:Object = ImgUtil.getImg(ImgType.Copy,"copysets");
         for(idcopyset in copysests)
         {
            try
            {
               ary.push(parseInt(idcopyset));
            }
            catch(error:Error)
            {
            }
         }
         return ary;
      }
      
      public static function getJueDouIcon(param1:String) : MovieClip
      {
         var _loc2_:ByteArrayImage = new ByteArrayImage();
         var _loc3_:Object = ImgUtil.getImg(ImgType.Buff,"PK");
         _loc2_.data = ObjectAccessor.getFromObject(_loc3_,[param1,"icon","value"]);
         _loc2_.origin = ObjectAccessor.getFromObject(_loc3_,[param1,"icon","origin"]);
         return _loc2_;
      }
   }
}

