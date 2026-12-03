package com.mxw.uifl.controls.pet
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.PicTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.enums.PetAptitude;
   import com.mxw.data.skill.SkillInfo;
   import com.mxw.roles.avatar.PetSprite;
   import com.mxw.roles.data.PetAddValue;
   import com.mxw.roles.enums.ActionPet;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.controls.equip.ItemCaiLiaoBox;
   import com.mxw.uifl.controls.skill.SkillCell;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextFieldAutoSize;
   
   public class PetRongHunTab extends Sprite
   {
      
      private var _skillDesc:TextArea2;
      
      private var _rhItem:ItemCaiLiaoBox;
      
      private var _petName:MGlowLabel;
      
      private var _rhDesc:TextArea2;
      
      private var _rongHunBtn:MButton3;
      
      private var _petInfoBg:Sprite;
      
      private var _jiantiLabel:MGlowLabel;
      
      private var _lingqiaoLabel:MGlowLabel;
      
      private var _rhPetLevel:MGlowLabel;
      
      private var _downBg:Sprite;
      
      private var _petData:PetAddValue;
      
      private var _petMovie:PetSprite;
      
      private var _rhTiShi:MGlowLabel;
      
      private var _rhPetName:MGlowLabel;
      
      private var _rhItemDesc:MGlowLabel;
      
      private var _yuLanLabel:MGlowLabel;
      
      private var _petBg:Sprite;
      
      private var _fangyuLabel:MGlowLabel;
      
      private var _curIndex:int;
      
      private var _qianliLabel:MGlowLabel;
      
      private var _skillCell:SkillCell;
      
      private var _wsRealNameArr:Array;
      
      private var _wsNameArr:Array;
      
      private var _configure:Object;
      
      private var _rhMoney:MGlowLabel;
      
      private var _gongjiLabel:MGlowLabel;
      
      private const TOPQIANLI:int = 6198;
      
      private var _rhBg:Sprite;
      
      private var _skillName:MGlowLabel;
      
      private var _yuLanWindow:RongHunYuLanWindow;
      
      public function PetRongHunTab()
      {
         super();
         this.mouseEnabled = false;
         this.initbg();
         this.initYuLan();
         this.initSkillInfo();
         this.initRongHun();
         this.updateView(null);
         EventManager.addEventListener(EventManager.ITEM_DATAS_CHANGED,this.onItemDataChanged);
      }
      
      private function setWeiShouInfo(param1:int) : void
      {
         var _loc4_:SkillInfo = null;
         this._yuLanLabel.visible = false;
         this._curIndex = param1;
         var _loc2_:int = int(PetManager.getInstance().petID[param1]);
         this.showYuLanWindow(_loc2_);
         this.drawPetMovie(_loc2_);
         this.updateWeiShouView();
         var _loc3_:String = this.getWeiShouName(_loc2_) as String;
         this._petName.htmlText = CN.replaceString(LangUtil.get("PET_RONGHUN_PETNAME"),_loc3_);
         _loc4_ = new SkillInfo();
         _loc4_.id = PetManager.getInstance().skills[param1];
         _loc4_.skillLevel = 1;
         this.setPetSkill(_loc4_);
         this._configure = this.getConfiure(_loc2_);
         if(!this._configure)
         {
            return;
         }
         this._rhMoney.htmlText = CN.replaceString(LangUtil.get("PET_RONGHUN_MONEY_TXT"),this._configure["needMoney"]);
         var _loc5_:int = int(this._configure["needItemId"]);
         this._rhItem.itemCell.itemData = ItemFactory.createSingleItem(_loc5_);
         this._rhItem.itemCell.label = this._configure["needItemCnt"];
         this.validateItem();
      }
      
      public function destroy() : void
      {
         var _loc1_:MButton3 = null;
         this.removePetMovie();
         this.closeYuLanWindow();
         for each(_loc1_ in this._wsNameArr)
         {
            if(_loc1_.hasEventListener(MouseEvent.CLICK))
            {
               _loc1_.removeEventListener(MouseEvent.CLICK,this.onWeiShouHandler);
            }
         }
         this._rongHunBtn.removeEventListener(MouseEvent.CLICK,this.onRongHunHandler);
         while(numChildren > 0)
         {
            removeChildAt(0);
         }
      }
      
      private function updateView(param1:PetAddValue) : void
      {
         if(!param1)
         {
            return;
         }
         this._rhPetName.htmlText = CN.replaceString(LangUtil.get("PET_RONGHUN_PETNAME_TXT"),param1.detailName);
         this._rhPetLevel.htmlText = CN.replaceString(LangUtil.get("PET_RONGHUN_PETLEVEL_TXT"),param1.petData.level);
         var _loc2_:int = this._petData.petData.potentialRealApAtk;
         var _loc3_:int = this._petData.petData.potentialRealApDef;
         var _loc4_:int = this._petData.petData.potentialRealApDex;
         var _loc5_:int = this._petData.petData.potentialRealApStr;
         var _loc6_:int = _loc2_ + _loc3_ + _loc4_ + _loc5_;
         this._qianliLabel.htmlText = CN.replaceString(LangUtil.get("PET_RONGHUN_QIANLI_TXT"),_loc6_,0);
         this._gongjiLabel.htmlText = CN.replaceString(LangUtil.get("PET_RONGHUN_GONGJI_TXT"),_loc2_,0);
         this._lingqiaoLabel.htmlText = CN.replaceString(LangUtil.get("PET_RONGHUN_LINGQIAO_TXT"),_loc4_,0);
         this._fangyuLabel.htmlText = CN.replaceString(LangUtil.get("PET_RONGHUN_FANGYU_TXT"),_loc3_,0);
         this._jiantiLabel.htmlText = CN.replaceString(LangUtil.get("PET_RONGHUN_JIANTI_TXT"),_loc5_,0);
         this._rhMoney.htmlText = CN.replaceString(LangUtil.get("PET_RONGHUN_MONEY_TXT"),0);
         this.removePetMovie();
         this._petName.htmlText = CN.replaceString(LangUtil.get("PET_RONGHUN_PETNAME"),"");
         this.setPetSkill(null);
         this._rhItem.itemCell.itemData = null;
         this._rhItem.label.text = "";
         this._rhItem.itemCell.label = "";
      }
      
      private function getWeiShouName(param1:int) : Object
      {
         var _loc2_:Object = null;
         if(param1 > 0)
         {
            _loc2_ = PicTool.getPetObject(param1);
            return ObjectAccessor.getFromObject(_loc2_,["info","name"]);
         }
         return null;
      }
      
      private function onRongHunHandler(param1:MouseEvent) : void
      {
         if(PetManager.getInstance().isWeiShouPet(this._petData.petData.itemId))
         {
            API.ui.addNotice(LangUtil.get("PET_RONGHUN_TISHI_1"));
            return;
         }
         if(this._petData.petData.aptitude < PetAptitude.PREEMINENCE)
         {
            API.ui.addNotice(LangUtil.get("PET_RONGHUN_TISHI_2"));
            return;
         }
         var _loc2_:Number = this._petData.petData.uniqueId;
         PetManager.getInstance().requestRongHun(_loc2_,this._curIndex);
      }
      
      private function onItemDataChanged(param1:Event) : void
      {
         this.validateItem();
      }
      
      private function initRongHun() : void
      {
         this._rhTiShi = new MGlowLabel();
         this._rhTiShi.adjustContent = false;
         this._rhTiShi.width = 200;
         this._rhTiShi.height = 20;
         this._rhTiShi.x = this._downBg.x + UIConfig.CONTENT_GAP;
         this._rhTiShi.y = this._downBg.y + UIConfig.BORDER_GAP;
         this._rhTiShi.color = UIConfig.UI_ORANGE;
         this._rhTiShi.htmlText = LangUtil.get("PET_RONGHUN_TISHI_TXT");
         addChild(this._rhTiShi);
         this._rhPetName = new MGlowLabel();
         this._rhPetName.adjustContent = false;
         this._rhPetName.width = 200;
         this._rhPetName.height = 20;
         this._rhPetName.x = this._downBg.x + UIConfig.CONTENT_GAP;
         this._rhPetName.y = this._rhTiShi.y + this._rhTiShi.height - 5;
         addChild(this._rhPetName);
         this._rhPetLevel = new MGlowLabel();
         this._rhPetLevel.adjustContent = false;
         this._rhPetLevel.width = 200;
         this._rhPetLevel.height = 20;
         this._rhPetLevel.x = this._downBg.x + UIConfig.CONTENT_GAP;
         this._rhPetLevel.y = this._rhPetName.y + this._rhPetName.height - UIConfig.BORDER_GAP;
         addChild(this._rhPetLevel);
         this._rhItemDesc = new MGlowLabel();
         this._rhItemDesc.adjustContent = false;
         this._rhItemDesc.width = 65;
         this._rhItemDesc.height = 20;
         this._rhItemDesc.x = this._downBg.x + UIConfig.CONTENT_GAP;
         this._rhItemDesc.y = this._rhPetLevel.y + this._rhPetLevel.height - UIConfig.BORDER_GAP;
         this._rhItemDesc.htmlText = LangUtil.get("PET_RONGHUN_ITEMDESC_TXT");
         addChild(this._rhItemDesc);
         this._rhItem = new ItemCaiLiaoBox(true);
         this._rhItem.width = 50;
         this._rhItem.label.text = "";
         this._rhItem.setPosition(this._rhItemDesc.x + this._rhItemDesc.width,this._rhItemDesc.y - 16);
         addChild(this._rhItem);
         this._rhMoney = new MGlowLabel();
         this._rhMoney.adjustContent = false;
         this._rhMoney.width = 200;
         this._rhMoney.height = 20;
         this._rhMoney.x = this._downBg.x + UIConfig.CONTENT_GAP;
         this._rhMoney.y = this._downBg.y + this._downBg.height - this._rhMoney.height - UIConfig.BORDER_GAP;
         this._rhMoney.align = "left";
         addChild(this._rhMoney);
         this._rhBg = new MPane_background();
         this._rhBg.width = 193;
         this._rhBg.height = 133;
         this._rhBg.x = this._petInfoBg.x;
         this._rhBg.y = this._downBg.y + UIConfig.BORDER_GAP;
         addChild(this._rhBg);
         this._rhDesc = new TextArea2();
         this._rhDesc.adjustContent = false;
         this._rhDesc.hasGlow = true;
         this._rhDesc.paddingH = 0;
         this._rhDesc.leading = 4;
         this._rhDesc.setSize(this._rhBg.width - UIConfig.BORDER_GAP,this._rhBg.height);
         this._rhDesc.setPosition(this._rhBg.x + UIConfig.BORDER_GAP,this._rhBg.y + UIConfig.BORDER_GAP);
         this._rhDesc.htmlText = LangUtil.get("PET_RONGHUN_DESC_TXT");
         addChild(this._rhDesc);
      }
      
      private function drawPetMovie(param1:int) : void
      {
         this.removePetMovie();
         this._petMovie = new PetSprite(this);
         this._petMovie.skin = param1;
         this._petMovie.setAction(ActionPet.stand0);
         this._petMovie.render();
         this._petMovie.play();
         this._petMovie.mouseEnabled = this._petMovie.mouseChildren = false;
         this._petMovie.x = 100;
         this._petMovie.y = 102;
         var _loc2_:int = this.getChildIndex(this._petBg);
         addChildAt(this._petMovie,_loc2_ + 1);
         if(PetManager.getInstance().isWeiShouPet(param1))
         {
            this._petMovie.scaleX = 0.5;
            this._petMovie.scaleY = 0.5;
         }
         API.customHander.addTick(this._petMovie);
      }
      
      private function updateWeiShouView() : void
      {
         if(!this._petData)
         {
            return;
         }
         var _loc1_:int = this.TOPQIANLI;
         var _loc2_:int = this.TOPQIANLI;
         var _loc3_:int = this.TOPQIANLI;
         var _loc4_:int = this.TOPQIANLI;
         var _loc5_:int = _loc1_ + _loc2_ + _loc3_ + _loc4_;
         this._qianliLabel.htmlText = CN.replaceString(LangUtil.get("PET_RONGHUN_QIANLI_TXT"),_loc5_);
         this._gongjiLabel.htmlText = CN.replaceString(LangUtil.get("PET_RONGHUN_GONGJI_TXT"),_loc1_);
         this._lingqiaoLabel.htmlText = CN.replaceString(LangUtil.get("PET_RONGHUN_LINGQIAO_TXT"),_loc3_);
         this._fangyuLabel.htmlText = CN.replaceString(LangUtil.get("PET_RONGHUN_FANGYU_TXT"),_loc2_);
         this._jiantiLabel.htmlText = CN.replaceString(LangUtil.get("PET_RONGHUN_JIANTI_TXT"),_loc4_);
      }
      
      private function onWeiShouHandler(param1:MouseEvent) : void
      {
         var _loc2_:String = param1.target.name;
         this.setWeiShouInfo(int(_loc2_));
      }
      
      private function validateItem() : void
      {
         if(!this._configure)
         {
            return;
         }
         var _loc1_:int = int(this._configure["needItemCnt"]);
         var _loc2_:int = int(this._configure["needItemId"]);
         if(_loc1_ <= 0)
         {
            return;
         }
         var _loc3_:int = int(API.dataCenter.isBagExistItem(_loc2_));
         if(_loc3_ < _loc1_)
         {
            this._rhItem.applyGrayFilter();
         }
         else
         {
            this._rhItem.applyGrayFilter(false);
         }
      }
      
      private function initYuLan() : void
      {
         var _loc7_:Array = null;
         var _loc8_:String = null;
         var _loc9_:Boolean = false;
         var _loc10_:MButton3 = null;
         this._petBg = new PetPic_background();
         this._petBg.width = 188;
         this._petBg.height = 100;
         this._petBg.x = UIConfig.BORDER_GAP;
         this._petBg.y = UIConfig.BORDER_GAP + 2;
         addChild(this._petBg);
         this._petBg.mouseEnabled = this._petBg.mouseChildren = false;
         this._yuLanLabel = new MGlowLabel();
         this._yuLanLabel.adjustContent = false;
         this._yuLanLabel.width = 188;
         this._yuLanLabel.height = 30;
         this._yuLanLabel.x = this._petBg.x;
         this._yuLanLabel.y = this._petBg.y;
         this._yuLanLabel.color = UIConfig.UI_WHITE;
         this._yuLanLabel.text = LangUtil.get("PET_RONGHUN_YULANLABEL");
         this._yuLanLabel.align = TextFieldAutoSize.CENTER;
         this._yuLanLabel.fontSize = 16;
         addChild(this._yuLanLabel);
         this._petInfoBg = new MPane_background();
         this._petInfoBg.width = 197;
         this._petInfoBg.height = 172;
         this._petInfoBg.x = this._petBg.x + this._petBg.width + UIConfig.TEXT_GAP;
         this._petInfoBg.y = this._petBg.y;
         addChild(this._petInfoBg);
         var _loc1_:MGlowLabel = new MGlowLabel();
         _loc1_.adjustContent = false;
         _loc1_.width = 200;
         _loc1_.height = 20;
         _loc1_.x = this._petBg.x;
         _loc1_.y = this._petBg.y + this._petBg.height - 18;
         _loc1_.color = UIConfig.UI_RED;
         _loc1_.text = LangUtil.get("PET_LABEL_DESC");
         _loc1_.align = TextFieldAutoSize.CENTER;
         addChild(_loc1_);
         this._wsRealNameArr = LangUtil.get("PET_RONGHUN_REAL_NAME").split("#");
         this._wsNameArr = [];
         var _loc2_:Array = LangUtil.get("PET_RONGHUN_NAME").split("#");
         var _loc3_:int = int(_loc2_.length);
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:uint = 0;
         while(_loc6_ < _loc3_)
         {
            if(_loc6_ % 3 == 0 && _loc6_ != 0)
            {
               _loc4_++;
               _loc5_ = 0;
            }
            _loc7_ = (_loc2_[_loc6_] as String).split("$");
            _loc8_ = _loc7_[0];
            _loc9_ = _loc7_[1] == 1 ? true : false;
            _loc10_ = new MButtonF();
            _loc10_.width = UIConfig.btn_width_three;
            _loc10_.text = _loc8_;
            _loc10_.name = _loc6_ + "";
            _loc10_.enabled = _loc9_;
            _loc10_.x = this._petBg.x + UIConfig.BORDER_GAP + (_loc10_.width + 2 * UIConfig.CONTENT_GAP) * _loc5_;
            _loc10_.y = this._petBg.y + this._petBg.height + UIConfig.TEXT_GAP + _loc4_ * (_loc10_.height + 2);
            addChild(_loc10_);
            if(_loc9_)
            {
               _loc10_.addEventListener(MouseEvent.CLICK,this.onWeiShouHandler);
            }
            _loc5_++;
            this._wsNameArr.push(_loc10_);
            _loc6_++;
         }
      }
      
      public function update(param1:PetAddValue) : void
      {
         this._curIndex = -1;
         this._yuLanLabel.visible = true;
         this._petData = param1;
         this.updateView(param1);
         this.setWeiShouInfo(2);
      }
      
      private function initbg() : void
      {
         this._downBg = new MPane_background();
         this._downBg.width = 387;
         this._downBg.height = 143;
         this._downBg.x = UIConfig.BORDER_GAP;
         this._downBg.y = 182;
         addChild(this._downBg);
         this._rongHunBtn = new MButtonF();
         this._rongHunBtn.text = LangUtil.get("PET_BTN_STARTRONGHUN");
         this._rongHunBtn.isDelay = true;
         this._rongHunBtn.isScale9Grid = true;
         this._rongHunBtn.width = UIConfig.btn_width_four;
         this._rongHunBtn.x = this._downBg.x + this._downBg.width - this._rongHunBtn.width - UIConfig.CONTENT_GAP + 10;
         this._rongHunBtn.y = this._downBg.y + this._downBg.height + UIConfig.TEXT_GAP - 2;
         this.addChild(this._rongHunBtn);
         this._rongHunBtn.addEventListener(MouseEvent.CLICK,this.onRongHunHandler);
      }
      
      private function initSkillInfo() : void
      {
         this._petName = new MGlowLabel();
         this._petName.adjustContent = false;
         this._petName.width = 180;
         this._petName.height = 20;
         this._petName.x = this._petInfoBg.x + UIConfig.BORDER_GAP;
         this._petName.y = this._petInfoBg.y + UIConfig.BORDER_GAP;
         this._petName.align = TextFieldAutoSize.LEFT;
         this._petName.htmlText = CN.replaceString(LangUtil.get("PET_RONGHUN_PETNAME"),"");
         addChild(this._petName);
         this._skillCell = new SkillCellF();
         this._skillCell.x = this._petName.x + UIConfig.BORDER_GAP;
         this._skillCell.y = this._petName.y + this._petName.height;
         this._skillCell.setFloorTextVisible(false);
         addChild(this._skillCell);
         this._skillName = new MGlowLabel();
         this._skillName.adjustContent = false;
         this._skillName.width = 150;
         this._skillName.height = 20;
         this._skillName.x = this._skillCell.x + this._skillCell.width;
         this._skillName.y = this._skillCell.y;
         addChild(this._skillName);
         this._skillDesc = new TextArea2(UIConfig.UI_ORANGE);
         this._skillDesc.adjustContent = false;
         this._skillDesc.hasGlow = true;
         this._skillDesc.paddingH = 0;
         this._skillDesc.leading = 2;
         this._skillDesc.setSize(140,37);
         this._skillDesc.setPosition(this._skillName.x,this._skillName.y + 15);
         addChild(this._skillDesc);
         var _loc1_:Sprite = new LineHPicF();
         _loc1_.x = this._petName.x;
         _loc1_.y = this._skillDesc.y + this._skillDesc.height;
         _loc1_.width = this._petInfoBg.width - 10;
         addChild(_loc1_);
         var _loc2_:int = 18;
         this._qianliLabel = new MGlowLabel();
         this._qianliLabel.adjustContent = false;
         this._qianliLabel.width = 180;
         this._qianliLabel.height = 20;
         this._qianliLabel.x = this._skillCell.x + UIConfig.CONTENT_GAP;
         this._qianliLabel.y = this._skillDesc.y + this._skillDesc.height;
         addChild(this._qianliLabel);
         this._gongjiLabel = new MGlowLabel();
         this._gongjiLabel.adjustContent = false;
         this._gongjiLabel.width = 180;
         this._gongjiLabel.height = 20;
         this._gongjiLabel.x = this._skillCell.x + UIConfig.CONTENT_GAP;
         this._gongjiLabel.y = this._qianliLabel.y + _loc2_;
         addChild(this._gongjiLabel);
         this._lingqiaoLabel = new MGlowLabel();
         this._lingqiaoLabel.adjustContent = false;
         this._lingqiaoLabel.width = 180;
         this._lingqiaoLabel.height = 20;
         this._lingqiaoLabel.x = this._skillCell.x + UIConfig.CONTENT_GAP;
         this._lingqiaoLabel.y = this._gongjiLabel.y + _loc2_;
         addChild(this._lingqiaoLabel);
         this._fangyuLabel = new MGlowLabel();
         this._fangyuLabel.adjustContent = false;
         this._fangyuLabel.width = 180;
         this._fangyuLabel.height = 20;
         this._fangyuLabel.x = this._skillCell.x + UIConfig.CONTENT_GAP;
         this._fangyuLabel.y = this._lingqiaoLabel.y + _loc2_;
         addChild(this._fangyuLabel);
         this._jiantiLabel = new MGlowLabel();
         this._jiantiLabel.adjustContent = false;
         this._jiantiLabel.width = 180;
         this._jiantiLabel.height = 20;
         this._jiantiLabel.x = this._skillCell.x + UIConfig.CONTENT_GAP;
         this._jiantiLabel.y = this._fangyuLabel.y + _loc2_;
         addChild(this._jiantiLabel);
      }
      
      private function testDraw(param1:Sprite) : void
      {
         param1.graphics.beginFill(16711935,0.5);
         param1.graphics.drawRect(0,0,param1.width,param1.height);
         param1.graphics.endFill();
      }
      
      private function getConfiure(param1:int) : Object
      {
         var _loc2_:Object = null;
         if(param1 > 0)
         {
            _loc2_ = PicTool.getPetObject(param1);
            return ObjectAccessor.getFromObject(_loc2_,["info","evolution"]);
         }
         return null;
      }
      
      private function setPetSkill(param1:SkillInfo) : void
      {
         var _loc2_:Object = null;
         if(param1)
         {
            _loc2_ = API.dataCenter.createPetSkillObject(param1.id,param1.skillLevel);
            this._skillCell.setCellPetValue(_loc2_);
            this._skillName.htmlText = CN.replaceString(LangUtil.get("PET_RONGHUN_SKILLNAME"),_loc2_["name"]);
            this._skillDesc.htmlText = CN.replaceString(LangUtil.get("PET_RONGHUN_SKILLDESC"),_loc2_["effectInstruction"]);
         }
         else
         {
            this._skillName.htmlText = CN.replaceString(LangUtil.get("PET_RONGHUN_SKILLNAME"),"");
            this._skillDesc.htmlText = CN.replaceString(LangUtil.get("PET_RONGHUN_SKILLDESC"),"");
            this._skillCell.removeData();
         }
      }
      
      private function removePetMovie() : void
      {
         if(this._petMovie)
         {
            if(this._petMovie.parent)
            {
               this.removeChild(this._petMovie);
            }
            API.customHander.removeTick(this._petMovie);
            this._petMovie = null;
         }
      }
      
      private function showYuLanWindow(param1:int) : void
      {
         if(!this._yuLanWindow || !this._yuLanWindow.parent)
         {
            this._yuLanWindow = new RongHunYuLanWindow();
            this._yuLanWindow.x = 404;
            this._yuLanWindow.y = -6;
            this.addChild(this._yuLanWindow);
         }
         this._yuLanWindow.setPetSkin(param1);
      }
      
      private function closeYuLanWindow() : void
      {
         if(this._yuLanWindow)
         {
            this._yuLanWindow.destroy();
            if(this._yuLanWindow.parent)
            {
               this.removeChild(this._yuLanWindow);
            }
            this._yuLanWindow = null;
         }
      }
   }
}

