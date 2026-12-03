package com.mxw.uifl.controls.pet
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.LangUtilUI;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.enums.PetAptitude;
   import com.mxw.data.item.CocoPet;
   import com.mxw.data.skill.SkillInfo;
   import com.mxw.game.client.Client;
   import com.mxw.game.client.PetDataManage;
   import com.mxw.roles.avatar.PetSprite;
   import com.mxw.roles.data.PetAddValue;
   import com.mxw.roles.enums.ActionPet;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MCheckBox;
   import com.mxw.uifl.base.controls.MComboBox;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.controls.equip.ItemCaiLiaoBox;
   import com.mxw.uifl.controls.kuafu.KuaFuManager;
   import com.mxw.uifl.controls.skill.SkillCell;
   import fl.data.DataProvider;
   import fl.events.ListEvent;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   
   public class PetStrongTab extends Sprite
   {
      
      public static const TYPE_APT:int = 1;
      
      public static const TYPE_SAV:int = 2;
      
      public static const TYPE_APA:int = 3;
      
      public static const TYPE_APD:int = 4;
      
      public static const TYPE_APDEX:int = 5;
      
      public static const TYPE_APSTR:int = 6;
      
      private var _xingYunFuCell:ItemCaiLiaoBox;
      
      private var _typeStrong:int = 0;
      
      private var _xingYunCheckBox:MCheckBox;
      
      private var _top:Sprite;
      
      private var _mcombox:MComboBox;
      
      private var _upBg:Sprite;
      
      private var _petData:PetAddValue;
      
      private var _midBg:Sprite;
      
      private var _petMovie:PetSprite;
      
      private var _midCon:Sprite;
      
      private var _downCon:Sprite;
      
      private var _configureDescField:TextArea2;
      
      private var _zhiZiFuCell:ItemCaiLiaoBox;
      
      private var _btnAdd:MButton3;
      
      private var _xingYunComboBox:MComboBox;
      
      private var _upTxt:TextArea2;
      
      private var _configure:Object;
      
      private var _upCon:Sprite;
      
      public function PetStrongTab()
      {
         super();
         this.mouseEnabled = false;
         this.initTop();
         this.initUp();
         this.initMid();
         this.initDown();
         this.x = 10;
         this.y = 58;
         this._btnAdd = new MButtonF();
         this._btnAdd.text = CN.PETLAYERTAB_KAS_SHI_TI_SHI_BUTTON_NAME;
         this._btnAdd.isDelay = true;
         this._btnAdd.isScale9Grid = true;
         this._btnAdd.x = 320;
         this._btnAdd.y = 318;
         this.addChild(this._btnAdd);
         this._btnAdd.addEventListener(MouseEvent.CLICK,this.onClickHand);
         this._mcombox.dropdown.addEventListener(ListEvent.ITEM_CLICK,this.onChangeHand);
      }
      
      private function getType0() : String
      {
         return CN.PETSTRONGTAB_STRONG_DESC_13;
      }
      
      private function validateXinYunJing() : Boolean
      {
         if(this._xingYunCheckBox.selected && API.dataCenter.isBagExistItem(this._configure.helpItemId) < int(this._xingYunComboBox.selectedIndex + 1))
         {
            API.ui.addNotice(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_2[0],StringTool.getItemString(this._configure.helpItemId)));
            return false;
         }
         return true;
      }
      
      private function validateNeedItem() : Boolean
      {
         if(API.dataCenter.isBagExistItem(this._configure.needItemId) < this._configure.needItemCnt)
         {
            API.ui.addNotice(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_2[0],StringTool.getItemString(this._configure.needItemId)));
            return false;
         }
         return true;
      }
      
      public function setPetSkin(param1:int) : void
      {
         if(this._petMovie)
         {
            if(this._petMovie.parent)
            {
               this._petMovie.parent.removeChild(this._petMovie);
            }
            API.customHander.removeTick(this._petMovie);
            this._petMovie = null;
         }
         this._petMovie = new PetSprite(this);
         this._petMovie.skin = param1;
         this._petMovie.setAction(ActionPet.stand0);
         this._petMovie.render();
         this._petMovie.play();
         this._petMovie.mouseEnabled = this._petMovie.mouseChildren = false;
         this._downCon.addChild(this._petMovie);
         this._petMovie.x = 100;
         this._petMovie.y = 290;
         if(PetManager.getInstance().isWeiShouPet(param1))
         {
            this._petMovie.scaleX = 0.5;
            this._petMovie.scaleY = 0.5;
         }
         API.customHander.addTick(this._petMovie);
      }
      
      private function strongApt(param1:CocoPet) : void
      {
         this._upBg.height = 80;
         this._upTxt.height = 78;
         this._upTxt.htmlText = this.getStrongApt(param1);
         this._midCon.visible = true;
         while(this._midCon.numChildren)
         {
            this._midCon.removeChildAt(this._midCon.numChildren - 1);
         }
         this._midBg.height = 96;
         this._midBg.y = 116;
         this._midCon.addChild(this._midBg);
         if(this._xingYunCheckBox)
         {
            this._xingYunCheckBox.selected = this._xingYunComboBox.enabled = false;
         }
         var _loc2_:TextArea2 = this.getText(354,22,4142357);
         _loc2_.htmlText = "<font color=\'#f08900\'>" + CN.PETSTRONGTAB_CURRENT_PET_QIANLI + "</font>";
         _loc2_.x = this._upTxt.x;
         _loc2_.y = 121;
         this._midCon.addChild(_loc2_);
         var _loc3_:TextArea2 = this.getText(354,82,4142357);
         _loc3_.htmlText = this.getStrongAptPrm(param1);
         _loc3_.x = _loc2_.x;
         _loc3_.y = _loc2_.y + _loc2_.height;
         this._midCon.addChild(_loc3_);
         this._downCon.visible = true;
         while(this._downCon.numChildren)
         {
            this._downCon.removeChildAt(this._downCon.numChildren - 1);
         }
         var _loc4_:Sprite = new MPane_background();
         _loc4_.width = 382;
         _loc4_.height = 91;
         _loc4_.x = 4;
         _loc4_.y = 220;
         this._downCon.addChild(_loc4_);
         this._zhiZiFuCell = new ItemCaiLiaoBox(true);
         this._zhiZiFuCell.label.text = LangUtilUI.get("UI_46");
         this._zhiZiFuCell.x = 92;
         this._zhiZiFuCell.y = 221;
         var _loc5_:ItemData = ItemFactory.createSingleItem(this._configure.needItemId);
         _loc5_.count = this._configure.needItemCnt;
         this._zhiZiFuCell.itemCell.itemData = _loc5_;
         this._zhiZiFuCell.setSize(45,88);
         this.updateCells();
         this._downCon.addChild(this._zhiZiFuCell);
         var _loc6_:TextArea2 = this.getText(186,37,4142357);
         _loc6_.x = this._zhiZiFuCell.x + this._zhiZiFuCell.width + 5;
         _loc6_.y = this._zhiZiFuCell.y + 15;
         _loc6_.htmlText = this.getAptMoney(param1);
         this._downCon.addChild(_loc6_);
      }
      
      public function updateCells() : void
      {
         if(!this._configure)
         {
            return;
         }
         if(this._zhiZiFuCell)
         {
            if(API.dataCenter.isBagExistItem(this._configure.needItemId) < this._configure.needItemCnt)
            {
               this._zhiZiFuCell.applyGrayFilter();
            }
            else
            {
               this._zhiZiFuCell.applyGrayFilter(false);
            }
            this._zhiZiFuCell.itemCell.label = this._configure.needItemCnt + "";
         }
         if(this._xingYunFuCell)
         {
            if(API.dataCenter.isBagExistItem(this._configure.helpItemId) < 1)
            {
               this._xingYunFuCell.applyGrayFilter();
            }
            else
            {
               this._xingYunFuCell.applyGrayFilter(false);
            }
         }
      }
      
      private function getAptMoney(param1:CocoPet) : String
      {
         return this.getConfigureString(this.getPetAptitudeConfigure(param1));
      }
      
      private function getStrongApstr(param1:PetAddValue) : String
      {
         return CN.replaceString(CN.PETSTRONGTAB_STRONG_DESC_6,CN.PETWINDOW_JIANSHENQIANLI,param1.petData.potentialRealApStr,param1.petData.potentialTotalApStr) + "<br>" + CN.PETSTRONGTAB_STRONG_DESC_10 + "</font>";
      }
      
      private function updateUserCfg() : void
      {
         switch(this._typeStrong)
         {
            case TYPE_APSTR:
               UIConfig.userCfg.petjianTi.useXingYunFu = this._xingYunCheckBox.selected;
               UIConfig.userCfg.petjianTi.count = this._xingYunComboBox.selectedIndex;
               break;
            case TYPE_APDEX:
               UIConfig.userCfg.petLinQiao.useXingYunFu = this._xingYunCheckBox.selected;
               UIConfig.userCfg.petLinQiao.count = this._xingYunComboBox.selectedIndex;
               break;
            case TYPE_APD:
               UIConfig.userCfg.petDefend.useXingYunFu = this._xingYunCheckBox.selected;
               UIConfig.userCfg.petDefend.count = this._xingYunComboBox.selectedIndex;
               break;
            case TYPE_APA:
               UIConfig.userCfg.petAttack.useXingYunFu = this._xingYunCheckBox.selected;
               UIConfig.userCfg.petAttack.count = this._xingYunComboBox.selectedIndex;
         }
      }
      
      private function getName(param1:CocoPet) : String
      {
         if(param1 == null)
         {
            return " ";
         }
         return "<font><b>" + CN.PETWINDOW_NAME + " ： </b>" + param1.name + "<br>" + "<b>" + CN.PETWINDOW_LEVEL + "： </b>" + param1.level + "</font>";
      }
      
      private function onClickHand(param1:MouseEvent) : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         if(!this.validateNeedItem())
         {
            return;
         }
         if(!this.validateMoney())
         {
            return;
         }
         var _loc2_:int = 0;
         if(this._xingYunCheckBox)
         {
            _loc2_ = this._xingYunCheckBox.selected ? this._xingYunComboBox.selectedIndex + 1 : 0;
         }
         switch(this._mcombox.text)
         {
            case CN.PETSTRONGTAB_STRONG_NAMES[0]:
               Client.getInstance().requestPetRewash(this._petData.petData.uniqueId,1);
               break;
            case CN.PETSTRONGTAB_STRONG_NAMES[1]:
               Client.getInstance().requestPetChangeSavvy(this._petData.petData.uniqueId,1);
               break;
            case CN.PETSTRONGTAB_STRONG_NAMES[2]:
               if(this.validateXinYunJing())
               {
                  Client.getInstance().requestStrengthPotential(this._petData.petData.uniqueId,_loc2_,1);
               }
               break;
            case CN.PETSTRONGTAB_STRONG_NAMES[3]:
               if(this.validateXinYunJing())
               {
                  Client.getInstance().requestStrengthPotential(this._petData.petData.uniqueId,_loc2_,2);
               }
               break;
            case CN.PETSTRONGTAB_STRONG_NAMES[4]:
               if(this.validateXinYunJing())
               {
                  Client.getInstance().requestStrengthPotential(this._petData.petData.uniqueId,_loc2_,3);
               }
               break;
            case CN.PETSTRONGTAB_STRONG_NAMES[5]:
               if(this.validateXinYunJing())
               {
                  Client.getInstance().requestStrengthPotential(this._petData.petData.uniqueId,_loc2_,4);
               }
         }
      }
      
      private function getStrongSav(param1:CocoPet) : String
      {
         return CN.replaceString(CN.PETSTRONGTAB_STRONG_DESC_7,param1.savvy);
      }
      
      private function getPetStrongConfigureString(param1:CocoPet) : String
      {
         return this.getConfigureString(this.getPetStrongConfigure(param1));
      }
      
      private function xinYunJingSelectedHandler(param1:Event) : void
      {
         this._configureDescField.htmlText = this.getPetStrongConfigureString(this._petData.petData);
         this.updateUserCfg();
      }
      
      private function getText(param1:Number, param2:Number, param3:uint) : TextArea2
      {
         var _loc4_:TextArea2 = new TextArea2(param3);
         _loc4_.hasGlow = true;
         _loc4_.leading = 2;
         _loc4_.paddingH = _loc4_.paddingV = 0;
         _loc4_.setSize(param1,param2);
         return _loc4_;
      }
      
      private function initTop() : void
      {
         this._top = new Sprite();
         var _loc1_:MGlowLabel = new MGlowLabel();
         _loc1_.adjustContent = false;
         _loc1_.align = "right";
         _loc1_.width = 145;
         _loc1_.x = 8;
         _loc1_.y = 0;
         _loc1_.text = CN.PETSTRONGTAB_STRONG_PET_PROP_STR;
         this._top.addChild(_loc1_);
         this._mcombox = new MComboBox();
         this._mcombox.height = 20;
         this._mcombox.width = 160;
         this._mcombox.x = _loc1_.x + _loc1_.width;
         this._top.addChild(this._mcombox);
         var _loc2_:DataProvider = new DataProvider(CN.PETSTRONGTAB_STRONG_NAMES);
         this._mcombox.dataProvider = _loc2_;
         this.addChild(this._top);
         this._mcombox.selectedIndex = -1;
         this._mcombox.text = CN.PETSTRONGTAB_STRONG_TITLE;
         var _loc3_:LineHPicF = new LineHPicF();
         _loc3_.width = 390;
         _loc3_.y = 24;
         this.addChild(_loc3_);
      }
      
      private function getStrongApaPrm(param1:PetAddValue) : String
      {
         return "<font color=\'#ffffff\'>" + CN.replaceString(CN.PETSTRONGTAB_STRONG_DESC_5,param1.attack) + "<br>" + CN.replaceString(CN.PETSTRONGTAB_STRONG_DESC_2,param1.maxAttack) + "<br>" + "</font>";
      }
      
      private function getSavMoney(param1:CocoPet) : String
      {
         return this.getConfigureString(this.getPetSavConfigure(param1));
      }
      
      private function initMid() : void
      {
         this._midCon = new Sprite();
         this._midBg = new MPane_background();
         this._midBg.width = 382;
         this._midBg.height = 116;
         this._midBg.x = 4;
         this._midBg.y = 116;
         this._midCon.addChild(this._midBg);
         this.addChild(this._midCon);
      }
      
      public function setType(param1:int, param2:PetAddValue) : void
      {
         var _loc4_:String = null;
         var _loc5_:String = null;
         var _loc6_:Boolean = false;
         var _loc7_:int = 0;
         var _loc3_:int = this._typeStrong;
         this._typeStrong = param1;
         this._petData = param2;
         if(Boolean(this._zhiZiFuCell) && Boolean(this._zhiZiFuCell.parent))
         {
            this._zhiZiFuCell.parent.removeChild(this._zhiZiFuCell);
         }
         if(Boolean(this._xingYunFuCell) && Boolean(this._xingYunFuCell.parent))
         {
            this._xingYunFuCell.parent.removeChild(this._xingYunFuCell);
         }
         this._zhiZiFuCell = this._xingYunFuCell = null;
         switch(this._typeStrong)
         {
            case 0:
               this.initType(param2);
               return;
            case TYPE_APT:
               if(this._petData.petData.aptitude < PetDataManage.MAX_PET_APPITUDE)
               {
                  this._configure = this.getPetAptitudeConfigure(param2.petData);
                  if(int(this._configure.enable) == 1)
                  {
                     this.strongApt(param2.petData);
                     this._btnAdd.enabled = true;
                     this._mcombox.selectedIndex = this._typeStrong - 1;
                     return;
                  }
                  API.ui.addNotice(CN.PETSTRONGTAB_STRONG_PRPMPT_1);
               }
               else
               {
                  API.ui.addNotice(CN.PETSTRONGTAB_STRONG_PRPMPT_2);
               }
               if(_loc3_ == TYPE_APT)
               {
                  this._typeStrong = 0;
                  this.initType(param2);
                  return;
               }
               this._typeStrong = _loc3_;
               if(this._typeStrong == 0)
               {
                  this._mcombox.text = CN.PETSTRONGTAB_STRONG_TITLE;
                  break;
               }
               this._mcombox.text = CN.PETSTRONGTAB_STRONG_NAMES[this._typeStrong - 1];
               break;
            case TYPE_SAV:
               this._configure = this.getPetSavConfigure(param2.petData);
               this.strongSav(param2.petData);
               break;
            default:
               this._configure = this.getPetStrongConfigure(param2.petData);
               if(this._typeStrong == TYPE_APSTR)
               {
                  _loc4_ = this.getStrongApstr(param2);
                  _loc5_ = this.getStrongApstrPrm(param2);
                  _loc6_ = Boolean(UIConfig.userCfg.petjianTi.useXingYunFu);
                  _loc7_ = int(UIConfig.userCfg.petjianTi.count);
               }
               else if(this._typeStrong == TYPE_APDEX)
               {
                  _loc4_ = this.getStrongApdex(param2);
                  _loc5_ = this.getStrongApdexPrm(param2);
                  _loc6_ = Boolean(UIConfig.userCfg.petLinQiao.useXingYunFu);
                  _loc7_ = int(UIConfig.userCfg.petLinQiao.count);
               }
               else if(this._typeStrong == TYPE_APD)
               {
                  _loc4_ = this.getStrongApd(param2);
                  _loc5_ = this.getStrongApdPrm(param2);
                  _loc6_ = Boolean(UIConfig.userCfg.petDefend.useXingYunFu);
                  _loc7_ = int(UIConfig.userCfg.petDefend.count);
               }
               else if(this._typeStrong == TYPE_APA)
               {
                  _loc4_ = this.getStrongApa(param2);
                  _loc5_ = this.getStrongApaPrm(param2);
                  _loc6_ = Boolean(UIConfig.userCfg.petAttack.useXingYunFu);
                  _loc7_ = int(UIConfig.userCfg.petAttack.count);
               }
               this.createStrongView(param2.petData,_loc4_,_loc5_);
               this._xingYunCheckBox.selected = _loc6_;
               this._xingYunComboBox.selectedIndex = _loc7_;
               this._xingYunComboBox.enabled = this._xingYunCheckBox.selected;
               this._configureDescField.htmlText = this.getPetStrongConfigureString(param2.petData);
         }
         this._btnAdd.enabled = true;
         this._mcombox.selectedIndex = this._typeStrong - 1;
      }
      
      private function getStrongApdexPrm(param1:PetAddValue) : String
      {
         return "<font color=\'#ffffff\'>" + CN.replaceString(CN.PETSTRONGTAB_STRONG_DESC_1,param1.duck) + "<br>" + CN.replaceString(CN.PETSTRONGTAB_STRONG_DESC_2,param1.maxDuck) + "<br>" + "</font>";
      }
      
      private function getStrongApa(param1:PetAddValue) : String
      {
         return CN.replaceString(CN.PETSTRONGTAB_STRONG_DESC_6,CN.PETWINDOW_GONGJIQIANLI,param1.petData.potentialRealApAtk,param1.petData.potentialTotalApAtk) + "<br>" + CN.PETSTRONGTAB_STRONG_DESC_12 + "</font>";
      }
      
      private function getStrongApd(param1:PetAddValue) : String
      {
         return CN.replaceString(CN.PETSTRONGTAB_STRONG_DESC_6,CN.PETWINDOW_FANGYUQIANLI,param1.petData.potentialRealApDef,param1.petData.potentialTotalApDef) + "<br>" + CN.PETSTRONGTAB_STRONG_DESC_11 + "</font>";
      }
      
      public function update(param1:PetAddValue) : void
      {
         this.setType(this._typeStrong,param1);
      }
      
      private function validateMoney() : Boolean
      {
         if(API.dataCenter.cocoNuts < this._configure.needMoney)
         {
            API.ui.addNotice(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_2[0],CN.EQUIP_STRENGTH_FAIL_PROMPT_2[1]));
            return false;
         }
         return true;
      }
      
      private function initUp() : void
      {
         this._upCon = new Sprite();
         this._upBg = new MPane_background();
         this._upBg.width = 382;
         this._upBg.height = 80;
         this._upBg.x = 4;
         this._upBg.y = 30;
         this._upTxt = new TextArea2();
         this._upTxt.hasGlow = true;
         this._upTxt.leading = 3;
         this._upTxt.width = 360;
         this._upTxt.x = 16;
         this._upTxt.y = 35;
         this._upCon.addChild(this._upBg);
         this._upCon.addChild(this._upTxt);
         this.addChild(this._upCon);
      }
      
      private function strongSav(param1:CocoPet) : void
      {
         var _loc9_:int = 0;
         var _loc10_:SkillCell = null;
         var _loc11_:SkillInfo = null;
         var _loc12_:Object = null;
         var _loc13_:MGrid_background = null;
         var _loc14_:int = 0;
         var _loc15_:SkillCell = null;
         var _loc16_:Object = null;
         var _loc17_:MGrid_background = null;
         this._upTxt.htmlText = this.getStrongSav(param1);
         this._midCon.visible = true;
         this._upBg.height = 60;
         while(this._midCon.numChildren)
         {
            this._midCon.removeChildAt(this._midCon.numChildren - 1);
         }
         if(this._xingYunCheckBox)
         {
            this._xingYunCheckBox.selected = this._xingYunComboBox.enabled = false;
         }
         var _loc2_:MLabel = new MGlowLabel();
         _loc2_.color = UIConfig.UI_ORANGE;
         _loc2_.text = CN.PETSTRONGTAB_CURRENT_PET_SKILL;
         _loc2_.setPosition(0,90);
         this._midCon.addChild(_loc2_);
         var _loc3_:int = 0;
         while(_loc3_ < 8)
         {
            _loc9_ = _loc3_ == 0 ? 0 : 7;
            if(param1.skills[_loc3_])
            {
               _loc10_ = new SkillCellF();
               _loc11_ = param1.skills[_loc3_];
               _loc12_ = API.dataCenter.createPetSkillObject(_loc11_.id,_loc11_.skillLevel);
               _loc10_.setCellPetValue(_loc12_);
               _loc10_.setFloorTextVisible(false);
               this._midCon.addChild(_loc10_);
               _loc10_.x = (42 + _loc9_) * _loc3_ + 3;
               _loc10_.y = 110;
            }
            else
            {
               _loc13_ = new MGrid_background();
               this._midCon.addChild(_loc13_);
               _loc13_.x = (42 + _loc9_) * _loc3_ + 3;
               _loc13_.y = 110;
            }
            _loc3_++;
         }
         var _loc4_:MLabel = new MGlowLabel();
         _loc4_.color = 16777215;
         _loc4_.text = CN.PETSTRONGTAB_NOT_STUDY_PET_SKILL;
         _loc4_.setPosition(0,150);
         this._midCon.addChild(_loc4_);
         var _loc5_:Array = API.dataCenter.getPetCanStudySkills(param1.petId,param1.skills);
         _loc3_ = 0;
         while(_loc3_ < 8)
         {
            _loc14_ = _loc3_ == 0 ? 0 : 7;
            if(_loc5_[_loc3_])
            {
               _loc15_ = new SkillCellF();
               this._midCon.addChild(_loc15_);
               _loc16_ = API.dataCenter.createPetSkillObject(_loc5_[_loc3_],0);
               _loc15_.setCellPetValue(_loc16_);
               _loc15_.setFloorTextVisible(false);
               _loc15_.x = (42 + _loc14_) * _loc3_ + 3;
               _loc15_.y = 172;
            }
            else
            {
               _loc17_ = new MGrid_background();
               this._midCon.addChild(_loc17_);
               _loc17_.x = (42 + _loc9_) * _loc3_ + 3;
               _loc17_.y = 172;
            }
            _loc3_++;
         }
         this._downCon.visible = true;
         while(this._downCon.numChildren)
         {
            this._downCon.removeChildAt(this._downCon.numChildren - 1);
         }
         var _loc6_:Sprite = new MPane_background();
         _loc6_.width = 382;
         _loc6_.height = 91;
         _loc6_.x = 4;
         _loc6_.y = 220;
         this._downCon.addChild(_loc6_);
         this._zhiZiFuCell = new ItemCaiLiaoBox(true);
         this._zhiZiFuCell.label.text = LangUtilUI.get("UI_46");
         this._zhiZiFuCell.x = 92;
         this._zhiZiFuCell.y = 221;
         var _loc7_:ItemData = ItemFactory.createSingleItem(this._configure.needItemId);
         _loc7_.count = this._configure.needItemCnt;
         this._zhiZiFuCell.itemCell.itemData = _loc7_;
         this._zhiZiFuCell.setSize(45,88);
         this.updateCells();
         this._downCon.addChild(this._zhiZiFuCell);
         var _loc8_:TextArea2 = this.getText(186,37,4142357);
         _loc8_.x = this._zhiZiFuCell.x + this._zhiZiFuCell.width + 5;
         _loc8_.y = this._zhiZiFuCell.y + 15;
         _loc8_.htmlText = this.getSavMoney(param1);
         this._downCon.addChild(_loc8_);
      }
      
      private function initDown() : void
      {
         this._downCon = new Sprite();
         this.addChild(this._downCon);
      }
      
      private function getStrongAptPrm(param1:CocoPet) : String
      {
         var _loc2_:Object = ImgUtil.getImg(ImgType.Pet,param1.itemId);
         if(param1.aptitude != PetAptitude.PREEMINENCE)
         {
            _loc2_ = ObjectAccessor.getFromObject(_loc2_,["info","potential","values","apt" + (param1.aptitude + 1)]);
            return "<font color=\'#ffffff\'>" + CN.PETWINDOW_GONGJIQIANLI + " ：" + param1.potentialRealApAtk + "\t\t" + CN.PETWINDOW_GONGJIQIANLI + " ：" + _loc2_.min + "-" + _loc2_.max + "<br>" + CN.PETWINDOW_FANGYUQIANLI + " ：" + param1.potentialRealApDef + "\t\t" + CN.PETWINDOW_FANGYUQIANLI + " ：" + _loc2_.min + "-" + _loc2_.max + "<br>" + CN.PETWINDOW_LINGQIAOQIANLI + " ：" + param1.potentialRealApDex + "\t\t" + CN.PETWINDOW_LINGQIAOQIANLI + " ：" + _loc2_.min + "-" + _loc2_.max + "<br>" + CN.PETWINDOW_JIANSHENQIANLI + " ：" + param1.potentialRealApStr + "\t\t" + CN.PETWINDOW_JIANSHENQIANLI + " ：" + _loc2_.min + "-" + _loc2_.max + "<br>" + "</font>";
         }
         return "";
      }
      
      private function getStrongApt(param1:CocoPet) : String
      {
         return CN.replaceString(CN.PETSTRONGTAB_STRONG_DESC_8,PetAptitude.getApitudeName(param1.aptitude),PetAptitude.getApitudeName(param1.aptitude + 1));
      }
      
      private function getStrongApdPrm(param1:PetAddValue) : String
      {
         return "<font color=\'#ffffff\'>" + CN.replaceString(CN.PETSTRONGTAB_STRONG_DESC_4,param1.defend) + "<br>" + CN.replaceString(CN.PETSTRONGTAB_STRONG_DESC_2,param1.maxDefend) + "<br>" + "</font>";
      }
      
      private function getStrongApstrPrm(param1:PetAddValue) : String
      {
         return CN.replaceString(CN.PETSTRONGTAB_STRONG_DESC_3,param1.hp,param1.maxHp,param1.mp,param1.maxMp);
      }
      
      private function getConfigureString(param1:Object) : String
      {
         var _loc2_:int = int(param1.probability);
         if(Boolean(this._xingYunCheckBox) && this._xingYunCheckBox.selected)
         {
            _loc2_ += int(this._xingYunComboBox.selectedIndex + 1) * UIConfig.xingYunJingRatio;
         }
         return "<font color=\'#ffffff\'>" + CN.replaceString(CN.PETLAYERTAB_JIN_JIE_MONEY_PROMPT,param1.needMoney <= API.dataCenter.cocoNuts ? param1.needMoney : "<font color=\'#ff0000\'>" + param1.needMoney + "</font>") + "<br>" + CN.replaceString(CN.PETLAYERTAB_JIN_JIE_SUCCESS_PROMPT,_loc2_) + "%<br>" + "</font>";
      }
      
      private function checkBoxClickHandler(param1:MouseEvent) : void
      {
         var _loc2_:MCheckBox = param1.currentTarget as MCheckBox;
         this._xingYunComboBox.enabled = _loc2_.selected;
         this.xinYunJingSelectedHandler(null);
      }
      
      private function getPetStrongConfigure(param1:CocoPet) : Object
      {
         var _loc2_:Object = ImgUtil.getImg(ImgType.Pet,param1.itemId);
         return ObjectAccessor.getFromObject(_loc2_,["info","potential","apt" + param1.aptitude]);
      }
      
      private function initType(param1:PetAddValue) : void
      {
         this._btnAdd.enabled = false;
         this._mcombox.selectedIndex = -1;
         this._mcombox.text = CN.PETSTRONGTAB_STRONG_TITLE;
         this._upBg.height = 134;
         this._upTxt.height = 130;
         this._upTxt.htmlText = this.getType0();
         this._midCon.visible = false;
         while(this._downCon.numChildren)
         {
            this._downCon.removeChildAt(this._downCon.numChildren - 1);
         }
         var _loc2_:TextArea2 = this.getText(145,18,15763712);
         _loc2_.text = CN.PETSTRONGTAB_STRONG_PET_STR;
         _loc2_.x = 20;
         _loc2_.y = 170;
         this._downCon.addChild(_loc2_);
         var _loc3_:Sprite = new PetPic_background();
         _loc3_.width = 200;
         _loc3_.height = 110;
         _loc3_.x = 2;
         _loc3_.y = 192;
         this._downCon.addChild(_loc3_);
         var _loc4_:TextArea2 = this.getText(180,36,16777215);
         _loc4_.htmlText = this.getName(param1.petData);
         _loc4_.x = 212;
         _loc4_.y = 194;
         this._downCon.addChild(_loc4_);
         var _loc5_:LineHPicF = new LineHPicF();
         _loc5_.width = 180;
         _loc5_.x = 210;
         _loc5_.y = 232;
         this._downCon.addChild(_loc5_);
         var _loc6_:LineHPicF = new LineHPicF();
         _loc6_.width = 388;
         _loc6_.y = 312;
         this._downCon.addChild(_loc6_);
         var _loc7_:TextArea2 = this.getText(175,70,15763712);
         _loc7_.text = CN.PETSTRONGTAB_STRONG_PRPMPT_4;
         _loc7_.x = 212;
         _loc7_.y = 237;
         this._downCon.addChild(_loc7_);
         this.setPetSkin(this._petData.petData.petSkin);
      }
      
      private function getPetSavConfigure(param1:CocoPet) : Object
      {
         var _loc2_:Object = ImgUtil.getImg(ImgType.Pet,param1.itemId);
         return ObjectAccessor.getFromObject(_loc2_,["info","savvy","apt" + param1.aptitude]);
      }
      
      private function getPetAptitudeConfigure(param1:CocoPet) : Object
      {
         var _loc2_:Object = ImgUtil.getImg(ImgType.Pet,param1.itemId);
         var _loc3_:int = ObjectAccessor.getFromObject(_loc2_,["info","aptitude","enable"]);
         _loc2_ = ObjectAccessor.getFromObject(_loc2_,["info","aptitude","apt" + param1.aptitude]);
         _loc2_.enable = _loc3_;
         return _loc2_;
      }
      
      private function createStrongView(param1:CocoPet, param2:String, param3:String) : void
      {
         this._upTxt.htmlText = param2;
         this._midCon.visible = true;
         this._upBg.height = 80;
         while(this._midCon.numChildren)
         {
            this._midCon.removeChildAt(this._midCon.numChildren - 1);
         }
         this._midBg.height = 96;
         this._midBg.y = 116;
         this._midCon.addChild(this._midBg);
         var _loc4_:TextArea2 = this.getText(354,22,4142357);
         _loc4_.htmlText = "<font color=\'#f08900\'>" + CN.PETSTRONGTAB_TI_SHENG_XIAO_GUO + "</font>";
         _loc4_.x = this._upTxt.x;
         _loc4_.y = 121;
         this._midCon.addChild(_loc4_);
         var _loc5_:TextArea2 = this.getText(354,70,4142357);
         _loc5_.htmlText = param3;
         _loc5_.x = _loc4_.x;
         _loc5_.y = _loc4_.y + _loc4_.height;
         this._midCon.addChild(_loc5_);
         var _loc6_:TextArea2 = this.getText(354,20,4142357);
         _loc6_.htmlText = "<font color=\'#f08900\'>" + CN.PETSTRONGTAB_STRONG_PRPMPT_3 + "</font>";
         _loc6_.x = _loc4_.x;
         _loc6_.y = 189;
         this._midCon.addChild(_loc6_);
         this._downCon.visible = true;
         while(this._downCon.numChildren)
         {
            this._downCon.removeChildAt(this._downCon.numChildren - 1);
         }
         var _loc7_:Sprite = new MPane_background();
         _loc7_.width = 382;
         _loc7_.height = 91;
         _loc7_.x = 4;
         _loc7_.y = 220;
         this._downCon.addChild(_loc7_);
         this._zhiZiFuCell = new ItemCaiLiaoBox(true);
         this._zhiZiFuCell.label.text = LangUtilUI.get("UI_46");
         this._zhiZiFuCell.x = 15;
         this._zhiZiFuCell.y = 221;
         var _loc8_:ItemData = ItemFactory.createSingleItem(this._configure.needItemId);
         _loc8_.count = this._configure.needItemCnt;
         this._zhiZiFuCell.itemCell.itemData = _loc8_;
         this._zhiZiFuCell.setSize(45,88);
         this._xingYunFuCell = new ItemCaiLiaoBox(true);
         this._xingYunFuCell.label.text = LangUtilUI.get("UI_64");
         this._xingYunFuCell.x = 90;
         this._xingYunFuCell.y = 222;
         var _loc9_:ItemData = ItemFactory.createSingleItem(this._configure.helpItemId);
         this._xingYunFuCell.itemCell.itemData = _loc9_;
         this._xingYunFuCell.setSize(45,88);
         this._downCon.addChild(this._xingYunFuCell);
         this._downCon.addChild(this._zhiZiFuCell);
         this._xingYunCheckBox = new MCheckBoxF();
         this._xingYunCheckBox.upTextColor = this._xingYunCheckBox.downTextColor = this._xingYunCheckBox.overTextColor = UIConfig.UI_ORANGE;
         this._xingYunCheckBox.x = 180;
         this._xingYunCheckBox.y = 266;
         this._xingYunCheckBox.isScale9Grid = false;
         this._xingYunCheckBox.width = 102;
         this._xingYunCheckBox.text = LangUtil.get("EQUIP_STRENGTH_DESC_TEMPLATE_2");
         this._downCon.addChild(this._xingYunCheckBox);
         this._xingYunCheckBox.addEventListener(MouseEvent.CLICK,this.checkBoxClickHandler,false,0,true);
         this._xingYunComboBox = new MComboBox();
         this._xingYunComboBox.dataProvider = new DataProvider([1,2,3,4,5,6,7,8,9]);
         this._xingYunComboBox.addEventListener(Event.CHANGE,this.xinYunJingSelectedHandler,false,0,true);
         this._xingYunComboBox.width = 40;
         this._xingYunComboBox.height = 20;
         this._xingYunComboBox.x = 280;
         this._xingYunComboBox.y = 266;
         this.updateCells();
         this._configureDescField = this.getText(186,37,4142357);
         this._configureDescField.x = 200;
         this._configureDescField.y = this._zhiZiFuCell.y + 2;
         this._downCon.addChild(this._configureDescField);
         var _loc10_:MLabel = new MGlowLabel();
         _loc10_.adjustContent = false;
         _loc10_.width = 60;
         _loc10_.color = 16748800;
         _loc10_.x = 320;
         _loc10_.y = 266;
         _loc10_.text = CN.PETSTRONGTAB_XING_YUN_FU;
         this._downCon.addChild(_loc10_);
         this._downCon.addChild(this._xingYunComboBox);
      }
      
      public function destroy() : void
      {
         if(this._petMovie)
         {
            if(this._petMovie.parent)
            {
               this._petMovie.parent.removeChild(this._petMovie);
            }
            API.customHander.removeTick(this._petMovie);
            this._petMovie = null;
         }
         while(numChildren > 0)
         {
            removeChildAt(0);
         }
      }
      
      private function getStrongApdex(param1:PetAddValue) : String
      {
         return CN.replaceString(CN.PETSTRONGTAB_STRONG_DESC_6,CN.PETWINDOW_LINGQIAOQIANLI,param1.petData.potentialRealApDex,param1.petData.potentialTotalApDex) + "<br>" + CN.PETSTRONGTAB_STRONG_DESC_9 + "</font>";
      }
      
      private function onChangeHand(param1:ListEvent) : void
      {
         var _loc2_:Object = param1.item;
         var _loc3_:String = this._mcombox.selectedLabel;
         if(_loc2_.label == CN.PETSTRONGTAB_STRONG_NAMES[0])
         {
            this.setType(TYPE_APT,this._petData);
         }
         else if(_loc2_.label == CN.PETSTRONGTAB_STRONG_NAMES[1])
         {
            this.setType(TYPE_SAV,this._petData);
         }
         else if(_loc2_.label == CN.PETSTRONGTAB_STRONG_NAMES[2])
         {
            this.setType(TYPE_APA,this._petData);
         }
         else if(_loc2_.label == CN.PETSTRONGTAB_STRONG_NAMES[3])
         {
            this.setType(TYPE_APD,this._petData);
         }
         else if(_loc2_.label == CN.PETSTRONGTAB_STRONG_NAMES[4])
         {
            this.setType(TYPE_APDEX,this._petData);
         }
         else if(_loc2_.label == CN.PETSTRONGTAB_STRONG_NAMES[5])
         {
            this.setType(TYPE_APSTR,this._petData);
         }
      }
      
      public function updatePetSkills(param1:PetAddValue) : void
      {
         this._petData = param1;
         if(this._typeStrong == TYPE_SAV)
         {
            this._configure = this.getPetSavConfigure(param1.petData);
            this.strongSav(param1.petData);
         }
      }
   }
}

