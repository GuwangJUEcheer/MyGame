package com.mxw.uifl.controls.pet
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtilUI;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.enums.EquipmentPosition;
   import com.mxw.data.enums.PetAptitude;
   import com.mxw.data.item.CocoEquip;
   import com.mxw.data.item.CocoPet;
   import com.mxw.data.skill.SkillInfo;
   import com.mxw.game.client.Client;
   import com.mxw.game.client.DataCenter;
   import com.mxw.game.client.PetDataManage;
   import com.mxw.roles.avatar.PetSprite;
   import com.mxw.roles.data.PetAddValue;
   import com.mxw.roles.enums.ActionPet;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MCell;
   import com.mxw.uifl.base.controls.MDialog;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MToolTip;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.controls.tips.MToolTipText;
   import com.mxw.uifl.base.managers.CallaterManager;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.component.SimpleItemCell;
   import com.mxw.uifl.controls.skill.SkillCell;
   import fl.controls.List;
   import fl.data.DataProvider;
   import fl.events.ListEvent;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   import flash.text.TextFieldType;
   
   public class PetWindow extends UIWindow
   {
      
      private static const MaxSolt:int = 10;
      
      private var equip1:SimpleItemCell;
      
      private var equip3:SimpleItemCell;
      
      private var equip5:SimpleItemCell;
      
      private var equip2:SimpleItemCell;
      
      private var equip4:SimpleItemCell;
      
      private var _txtNum:MLabel;
      
      private var _tips:Array = [];
      
      private var _attribute:Sprite;
      
      private var _leftdownSkin:DisplayObject;
      
      private var _labApDef:TextTip;
      
      private var _barExp:MBarExpF;
      
      private var _isCreate:Boolean = false;
      
      private var _btnDel:MButton3;
      
      private var _txtLeve:TextArea2;
      
      private var _labApDex:TextTip;
      
      private var _leftUpSkin:DisplayObject;
      
      private var _btnShow:MButton3;
      
      private var _btnGive:MButton3;
      
      private var _labApStr:TextTip;
      
      private var _labLevel:TextTip;
      
      private var _iocnArr:Array = [];
      
      private var _barMengHuan:MBarExpF;
      
      private var _barApDef:MBarExpF;
      
      private var _petMananger:PetDataManage = PetDataManage.getInstance();
      
      private var _labExp:TextTip;
      
      private var _txtAptitude:TextArea2;
      
      private var _labName:TextTip;
      
      private var _txtSavvy:TextArea2;
      
      private var _barApDex:MBarExpF;
      
      private var _list:List;
      
      private var _btnHide:MButton3;
      
      private var _labSavvy:TextTip;
      
      private var _barApStr:MBarExpF;
      
      private var _txtMoney:TextArea2;
      
      private var _labMoney:TextTip;
      
      private var _labAptitude:TextTip;
      
      private var _petMovie:PetSprite;
      
      private var _promptDesc:TextArea2;
      
      private var _labApAtk:TextTip;
      
      private var _bmpMax:Sprite;
      
      private var _labChangeName:TextTip;
      
      private var _txtName:MLabel;
      
      private var _equipPanlSkin:DisplayObject;
      
      private var _bg:Sprite;
      
      private var _mengHuanTip:MToolTip;
      
      private var _txtMax:MGlowLabel;
      
      private var _barApAtk:MBarExpF;
      
      public var petTab:PetStudyWindow;
      
      private var _isDestroy:Boolean = false;
      
      public function PetWindow()
      {
         this.mouseEnabled = false;
         super(444,408);
         dats = [ImgType.ZhuangBei,ImgType.FuZhuWuPin,ImgType.XiaoHao];
         this.initWindowUI();
         this.initBG();
      }
      
      private function petAttckHandler() : void
      {
         this.initPet();
         var _loc1_:PetDataManage = this._petMananger;
         var _loc2_:CocoPet = _loc1_.getPetData(this._petMananger.currentPet);
         if(!_loc1_.isLevelEnough(_loc2_,CN.PETWINDOW_CHUZHAN_BTN_NAME))
         {
            return;
         }
         if(_loc2_.status == CocoPet.STATUS_NORMAL)
         {
            Client.getInstance().requestAttackOut(this._petMananger.currentPet);
         }
         else if(_loc2_.status == CocoPet.STATUS_ATTACK)
         {
            Client.getInstance().requestAttackBack(this._petMananger.currentPet);
         }
         else
         {
            API.ui.addNotice(CN.PETWINDOW_FUSHEN_OPERATION_PROMPT_1);
         }
      }
      
      private function onClickHand(param1:MouseEvent) : void
      {
         switch(param1.target)
         {
            case this._btnGive:
               this.selectedPet(this._petMananger.currentPet);
               break;
            case this._btnHide:
               this.petFuShenHandler();
               break;
            case this._btnShow:
               this.petAttckHandler();
               break;
            case this._btnDel:
               this.petFangShenHandler();
         }
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         var _loc4_:MToolTip = null;
         var _loc5_:SkillCell = null;
         this._isDestroy = true;
         if(this.petTab)
         {
            this.petTab.destroy();
            if(this.petTab.parent)
            {
               this.petTab.parent.removeChild(this.petTab);
            }
            this.petTab = null;
         }
         while(Boolean(this._attribute) && this._attribute.numChildren > 0)
         {
            this._attribute.removeChildAt(0);
         }
         if(this._petMovie)
         {
            API.customHander.removeTick(this._petMovie);
            this._petMovie.destroy();
            this._petMovie = null;
         }
         if(this._mengHuanTip)
         {
            this._mengHuanTip.removeTip();
         }
         while(this._tips.length > 0)
         {
            _loc4_ = this._tips.shift();
            _loc4_.removeTip();
         }
         var _loc2_:int = this._iocnArr ? int(this._iocnArr.length) : 0;
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc5_ = this._iocnArr[_loc3_];
            _loc5_.removeData();
            _loc3_++;
         }
         this._iocnArr = null;
         if(this.equip1)
         {
            this.equip1.destroy();
         }
         if(this.equip2)
         {
            this.equip2.destroy();
         }
         if(this.equip3)
         {
            this.equip3.destroy();
         }
         if(this.equip4)
         {
            this.equip4.destroy();
         }
         if(this.equip5)
         {
            this.equip5.destroy();
         }
         super.onCloseBtnClick(param1);
      }
      
      public function petPutOnEquip(param1:ItemData, param2:SimpleItemCell = null) : void
      {
         API.petHandler.petPutOnEquip(param1,param2);
      }
      
      private function destroy() : void
      {
         var _loc2_:MCell = null;
         this._barMengHuan.setData(0,0);
         this._barExp.setData(0,0);
         this._barApAtk.setData(0,0);
         this._barApDef.setData(0,0);
         this._barApDex.setData(0,0);
         this._barApStr.setData(0,0);
         if(!this._promptDesc)
         {
            this._promptDesc = this.getText(CN.PETWINDOW_TONGLINGSHOU_DESC,16777215,this._leftdownSkin.width - 10,this._leftdownSkin.height - 10);
            this._promptDesc.x = this._attribute.x;
            this._promptDesc.y = this._attribute.y;
            addChild(this._promptDesc);
         }
         this._txtName.text = " ";
         this._txtLeve.text = "";
         this._txtAptitude.text = "";
         this._txtSavvy.text = "";
         this._txtMoney.text = "";
         this._promptDesc.visible = true;
         this._btnHide.enabled = this._btnGive.enabled = this._btnShow.enabled = this._btnDel.enabled = false;
         if(this.petTab)
         {
            this.petTab.destroy();
            if(this.petTab.parent)
            {
               this.petTab.parent.removeChild(this.petTab);
            }
            this.petTab = null;
         }
         if(this._petMovie)
         {
            this._petMovie.destroy();
            API.customHander.removeTick(this._petMovie);
            this._petMovie = null;
         }
         while(this._attribute.numChildren)
         {
            this._attribute.removeChildAt(this._attribute.numChildren - 1);
         }
         if(this._mengHuanTip)
         {
            this._mengHuanTip.removeTip();
         }
         this.equip1.itemData = null;
         this.equip2.itemData = null;
         this.equip3.itemData = null;
         this.equip4.itemData = null;
         var _loc1_:int = 0;
         while(_loc1_ < this._iocnArr.length)
         {
            _loc2_ = this._iocnArr[_loc1_] as MCell;
            _loc2_.removeData();
            _loc1_++;
         }
         this.updateShouLanList();
      }
      
      public function updatePetStatus(param1:int) : void
      {
         if(this._isDestroy || !this._isCreate)
         {
            return;
         }
         if(param1 == CocoPet.STATUS_NORMAL)
         {
            this._btnHide.text = CN.PETWINDOW_FUSHEN_BTN_NAME;
            this._btnShow.text = CN.PETWINDOW_CHUZHAN_BTN_NAME;
            this._btnDel.enabled = true;
            this._btnHide.enabled = true;
            this._btnShow.enabled = true;
         }
         if(param1 == CocoPet.STATUS_SUMMON)
         {
            this._btnHide.text = CN.PETWINDOW_HUISHOU_BTN_NAME;
            this._btnShow.text = CN.PETWINDOW_CHUZHAN_BTN_NAME;
            this._btnShow.enabled = false;
            this._btnDel.enabled = false;
         }
         if(param1 == CocoPet.STATUS_ATTACK)
         {
            this._btnHide.enabled = false;
            this._btnShow.text = CN.PETWINDOW_HUISHOU_BTN_NAME;
            this._btnHide.text = CN.PETWINDOW_FUSHEN_BTN_NAME;
            this._btnShow.enabled = true;
            this._btnDel.enabled = false;
         }
      }
      
      private function onListHand(param1:ListEvent) : void
      {
         var _loc3_:int = 0;
         var _loc2_:Object = param1.item;
         if(_loc2_.name == CN.PETWINDOW_KUO_ZHAN_SHOU_LAN)
         {
            _loc3_ = PetDataManage.curSoltNum - 3;
            API.ui.content.showEnlargeWindow();
            if(API.ui.content.enlargeWindow)
            {
               API.ui.content.enlargeWindow.setData(_loc3_,2);
            }
            return;
         }
         if(_loc2_.id == 0)
         {
            return;
         }
         CallaterManager.callater(this.selectedPet,_loc2_.id);
      }
      
      private function updateUI(param1:PetAddValue) : void
      {
         this.updateShouLanList();
         this.updatePetProps(param1);
         this.setPetSkills(param1.petData.skills);
         this.updateCurrentEquip(param1.petData.equips);
      }
      
      private function petFangShenHandler() : void
      {
         var _loc1_:CocoPet = this._petMananger.getPetData(this._petMananger.currentPet);
         if(Boolean(_loc1_) && _loc1_.equips.length > 0)
         {
            API.ui.addNotice(CN.PETWINDOW_FANGCHENG_OPERATION_PROMPT_1);
            return;
         }
         MDialog.showMessageDialog(CN.PETWINDOW_FANGCHENG_OPERATION_PROMPT_2,PopUpMananger.stage,this.__conDelPet,true,MDialog.OK | MDialog.CANCEL);
      }
      
      private function showView() : void
      {
         if(this._isDestroy)
         {
            return;
         }
         this.initUI();
         this._list.addEventListener(ListEvent.ITEM_CLICK,this.onListHand,false,0,true);
         this.initPet();
         this.updateCurPet(this._petMananger.currentPet);
         EventManager.getInstance().addEventListener(EventManager.ITEM_DATAS_CHANGED,this.itemDataChangedHandler);
      }
      
      override protected function onDatReady() : void
      {
         CallaterManager.callater(this.showView);
      }
      
      public function updatePetSkin(param1:int, param2:Number) : void
      {
         if(param2 != this.currentPet)
         {
            return;
         }
         if(this._isDestroy || !this._isCreate)
         {
            return;
         }
         this.setPetMovie(param1);
         if(this.petTab)
         {
            this.petTab.updatePetSkin(param1);
         }
      }
      
      private function __conDelPet(param1:int) : void
      {
         if(param1 == MDialog.OK)
         {
            Client.getInstance().requestPetRelease(this._petMananger.currentPet);
         }
      }
      
      private function initBG() : void
      {
         var _loc7_:SkillCell = null;
         this._leftUpSkin = new MPane_background();
         this._leftUpSkin.width = 177;
         this._leftUpSkin.height = 136;
         this.addChild(this._leftUpSkin);
         this._leftdownSkin = new MPane_background();
         this._leftdownSkin.width = 177;
         this._leftdownSkin.height = 170;
         this.addChild(this._leftdownSkin);
         this._leftUpSkin.x = this._leftdownSkin.x = UIConfig.BORDER_GAP + UIConfig.CONTENT_GAP;
         this._leftUpSkin.y = UIConfig.CONTENT_GAP + UIConfig.BORDER_GAP + 27;
         this._leftdownSkin.y = this._leftUpSkin.y + this._leftUpSkin.height + UIConfig.BORDER_GAP;
         var _loc1_:Point = new Point();
         _loc1_.x = UIConfig.CONTENT_GAP + UIConfig.BORDER_GAP;
         _loc1_.y = this._leftdownSkin.y + this._leftdownSkin.height + UIConfig.BORDER_GAP;
         var _loc2_:int = 0;
         while(_loc2_ < 8)
         {
            _loc7_ = new SkillCellF();
            _loc7_.x = _loc1_.x + _loc7_.width * _loc2_ + UIConfig.CONTENT_GAP * _loc2_;
            _loc7_.y = _loc1_.y;
            _loc7_.setFloorTextVisible(false);
            this.addChild(_loc7_);
            this._iocnArr.push(_loc7_);
            _loc2_++;
         }
         this._equipPanlSkin = new PetPic_background();
         this._equipPanlSkin.x = this._leftUpSkin.x + this._leftUpSkin.width + UIConfig.BORDER_GAP;
         this._equipPanlSkin.y = this._leftUpSkin.y;
         this._equipPanlSkin.width = 236;
         this._equipPanlSkin.height = 108;
         this.addChild(this._equipPanlSkin);
         this.equip1 = new SimpleItemCell(false);
         this.equip2 = new SimpleItemCell(false);
         this.equip3 = new SimpleItemCell(false);
         this.equip4 = new SimpleItemCell(false);
         this.equip5 = new SimpleItemCell(false);
         this.equip1.x = this._equipPanlSkin.x + UIConfig.CONTENT_GAP;
         this.equip1.y = this._equipPanlSkin.y + 10;
         this.equip2.x = this.equip1.x;
         this.equip2.y = this.equip1.y + this.equip1.height + 4;
         this.equip3.x = this.equip1.x + 180;
         this.equip3.y = this.equip1.y;
         this.equip4.x = this.equip3.x;
         this.equip4.y = this.equip2.y;
         this.equip5.y = this.equip2.y;
         this.equip5.x = this.equip2.x + this.equip2.width + 5;
         this.equip1.nameField.text = CN.PET_EQUIP_STRS[0];
         this.equip2.nameField.text = CN.PET_EQUIP_STRS[1];
         this.equip3.nameField.text = CN.PET_EQUIP_STRS[2];
         this.equip4.nameField.text = CN.PET_EQUIP_STRS[3];
         this.equip5.nameField.text = CN.PET_EQUIP_STRS[4];
         this.addChild(this.equip1);
         this.addChild(this.equip2);
         this.addChild(this.equip3);
         this.addChild(this.equip4);
         this.addChild(this.equip5);
         this.equip1.dropItemFun = this.equip2.dropItemFun = this.equip3.dropItemFun = this.equip4.dropItemFun = this.equip5.dropItemFun = this.petPutOnEquip;
         this.equip1.clickFun = this.equip2.clickFun = this.equip3.clickFun = this.equip4.clickFun = this.equip5.clickFun = this.petTakeOffEquip;
         this.equip1.position = EquipmentPosition.PetA;
         this.equip2.position = EquipmentPosition.PetD;
         this.equip3.position = EquipmentPosition.PetC;
         this.equip4.position = EquipmentPosition.PetB;
         this.equip5.position = EquipmentPosition.PetE;
         var _loc3_:Sprite = new LineHPicF();
         var _loc4_:Sprite = new LineHPicF();
         var _loc5_:Sprite = new LineHPicF();
         _loc3_.width = _loc4_.width = _loc5_.width = this._equipPanlSkin.width;
         _loc3_.x = _loc4_.x = _loc5_.x = this._equipPanlSkin.x;
         _loc3_.y = 215;
         _loc4_.y = 255;
         _loc5_.y = 347;
         this.addChild(_loc3_);
         this.addChild(_loc4_);
         this.addChild(_loc5_);
         var _loc6_:Sprite = new LineHPicF();
         _loc6_.x = this._leftUpSkin.x + UIConfig.TEXT_GAP;
         _loc6_.y = this._leftUpSkin.y + UIConfig.BORDER_GAP + 15;
         _loc6_.width = this._leftUpSkin.width - UIConfig.TEXT_GAP * 2;
         this.addChild(_loc6_);
      }
      
      public function petTakeOffEquip(param1:ItemData) : void
      {
         API.petHandler.petTakeOffEquip(param1);
      }
      
      public function updatePetSkills(param1:PetAddValue) : void
      {
         if(this._isDestroy || !this._isCreate)
         {
            return;
         }
         this.setPetSkills(param1.petData.skills);
         this.petTab.updatePetSkills(param1);
      }
      
      public function petFuShenHandler() : void
      {
         this.initPet();
         var _loc1_:PetDataManage = this._petMananger;
         var _loc2_:CocoPet = _loc1_.getPetData(this._petMananger.currentPet);
         if(!_loc1_.isLevelEnough(_loc2_,CN.PETWINDOW_XIEDAI))
         {
            return;
         }
         if(_loc2_.status == CocoPet.STATUS_NORMAL)
         {
            API.petHandler.showFuShenPetProgress(this._petMananger.currentPet);
         }
         else if(_loc2_.status == CocoPet.STATUS_SUMMON)
         {
            Client.getInstance().requestCallBackPet(this._petMananger.currentPet);
         }
         else
         {
            API.ui.addNotice(CN.PETWINDOW_CHUZHAN_OPERATION_PROMPT_1);
         }
      }
      
      public function updatePetProps(param1:PetAddValue) : void
      {
         var _loc6_:TextThree = null;
         if(this._isDestroy || !this._isCreate)
         {
            return;
         }
         if(this._petMananger.currentPet != param1.petData.uniqueId)
         {
            return;
         }
         var _loc2_:Boolean = PetManager.getInstance().isWeiShouPet(param1.petData.itemId);
         this._txtName.text = param1.detailName;
         this._txtName.color = PetAptitude.getApitudeColor(param1.petData.aptitude,_loc2_);
         this._txtLeve.text = param1.petData.level.toString();
         this._txtAptitude.text = PetAptitude.getApitudeName(param1.petData.aptitude);
         this._txtSavvy.text = param1.petData.savvy.toString();
         this._txtMoney.text = param1.price.toString();
         this._barExp.setData(param1.petData.expReal,param1.maxExp);
         this._barApAtk.setData(param1.petData.potentialRealApAtk,param1.petData.potentialTotalApAtk,param1.potentialApAtkTitle);
         this._barApDef.setData(param1.petData.potentialRealApDef,param1.petData.potentialTotalApDef,param1.potentialApDefTitle);
         this._barApDex.setData(param1.petData.potentialRealApDex,param1.petData.potentialTotalApDex,param1.potentialApDexTitle);
         this._barApStr.setData(param1.petData.potentialRealApStr,param1.petData.potentialTotalApStr,param1.potentialApStrTitle);
         this._barMengHuan.setData(param1.mengHuanDu,param1.totalMengHuanDu);
         if(this._mengHuanTip)
         {
            this._mengHuanTip.removeTip();
         }
         var _loc3_:String = CN.PETWINDOW_MENG_HUAN_DU_TIP.replace("Z",param1.mengHuanDu + "");
         _loc3_ = _loc3_.replace("W",param1.wuXingMengHuanDu + "");
         _loc3_ = _loc3_.replace("Q",param1.qianLiMengHuanDu + "");
         _loc3_ = _loc3_.replace("J",param1.skillMengHuanDu + "");
         _loc3_ = _loc3_.replace("K",param1.lingZhuMengHuanDu + "");
         this._mengHuanTip = MToolTipText.createToolTip(PopUpMananger.stage,this._barMengHuan,_loc3_);
         var _loc4_:Array = new Array();
         while(this._attribute.numChildren)
         {
            this._attribute.removeChildAt(this._attribute.numChildren - 1);
         }
         _loc4_.push(new TextThree(CN.PET_PROP_STRS[0],param1.hp,param1.hpMengHuan,CN.PETWINDOW_JIANSHENQIANLI));
         _loc4_.push(new TextThree(CN.PET_PROP_STRS[1],param1.mp,param1.mpMengHuan,CN.PETWINDOW_JIANSHENQIANLI));
         _loc4_.push(new TextThree(CN.PET_PROP_STRS[2],param1.attack,param1.attackMengHuan,CN.PETWINDOW_GONGJIQIANLI));
         _loc4_.push(new TextThree(CN.PET_PROP_STRS[3],param1.defend,param1.defendMengHuan,CN.PETWINDOW_FANGYUQIANLI));
         _loc4_.push(new TextThree(CN.PET_PROP_STRS[4],param1.baoJi,param1.baoJiMengHuan,CN.PETWINDOW_LINGQIAOQIANLI));
         _loc4_.push(new TextThree(CN.PET_PROP_STRS[5],param1.duck,param1.duckMengHuan,CN.PETWINDOW_LINGQIAOQIANLI));
         _loc4_.push(new TextThree(CN.PET_PROP_STRS[6],param1.attackSpeed,param1.attackSpeedMengHuan,CN.PETWINDOW_PINGJIE));
         _loc4_.push(new TextThree(CN.PET_PROP_STRS[7],param1.moveSpeed,param1.moveSpeedMengHuan,CN.PETWINDOW_PINGJIE));
         var _loc5_:int = 0;
         while(_loc5_ < _loc4_.length)
         {
            _loc6_ = _loc4_[_loc5_];
            _loc6_.y = _loc6_.height * _loc5_;
            this._attribute.addChild(_loc6_);
            _loc5_++;
         }
         this.updatePetStatus(param1.petData.status);
         this._txtMax.text = "" + (param1.petData.potentialRealApAtk + param1.petData.potentialRealApDef + param1.petData.potentialRealApDex + param1.petData.potentialRealApStr);
         if(this.petTab)
         {
            this.petTab.updatePetProps(param1);
         }
      }
      
      public function updateIndex() : void
      {
      }
      
      private function createStudyWindow() : void
      {
         if(this.petTab == null)
         {
            this.petTab = new PetStudyWindow();
         }
         this.petTab.x = _width;
         this.petTab.y = 0;
         this.addChild(this.petTab);
      }
      
      private function onOpenStudyWindow(param1:MouseEvent) : void
      {
         var _loc4_:MDialog = null;
         var _loc2_:CocoPet = this._petMananger.getPetData(this._petMananger.currentPet);
         if(!_loc2_)
         {
            return;
         }
         var _loc3_:PetAddValue = new PetAddValue(_loc2_);
         switch(param1.currentTarget.text)
         {
            case CN.PETWINDOW_CHANGE_NAME:
               _loc4_ = MDialog.showInputDialog(CN.PETWINDOW_CHANGE_NAME_PROMPT,PopUpMananger.stage,this.__conChangeName);
               _loc4_.input.textField.text = _loc3_.petData.name;
               _loc4_.input.textField.setSelection(0,_loc3_.petData.name.length);
               _loc4_.input.textField.maxChars = 12;
               this.stage.focus = _loc4_.input.textField;
               break;
            case CN.PETWINDOW_PINGJI:
               this.createStudyWindow();
               this.petTab.setType(PetStudyWindow.TYPE_STRONG,_loc3_);
               this.petTab.tabStrong.setType(PetStrongTab.TYPE_APT,_loc3_);
               break;
            case CN.PETWINDOW_WU_XING:
               this.createStudyWindow();
               this.petTab.setType(PetStudyWindow.TYPE_STRONG,_loc3_);
               this.petTab.tabStrong.setType(PetStrongTab.TYPE_SAV,_loc3_);
               break;
            case CN.PETWINDOW_GONGJIQIANLI:
               this.createStudyWindow();
               this.petTab.setType(PetStudyWindow.TYPE_STRONG,_loc3_);
               this.petTab.tabStrong.setType(PetStrongTab.TYPE_APA,_loc3_);
               break;
            case CN.PETWINDOW_FANGYUQIANLI:
               this.createStudyWindow();
               this.petTab.setType(PetStudyWindow.TYPE_STRONG,_loc3_);
               this.petTab.tabStrong.setType(PetStrongTab.TYPE_APD,_loc3_);
               break;
            case CN.PETWINDOW_LINGQIAOQIANLI:
               this.createStudyWindow();
               this.petTab.setType(PetStudyWindow.TYPE_STRONG,_loc3_);
               this.petTab.tabStrong.setType(PetStrongTab.TYPE_APDEX,_loc3_);
               break;
            case CN.PETWINDOW_JIANSHENQIANLI:
               this.createStudyWindow();
               this.petTab.setType(PetStudyWindow.TYPE_STRONG,_loc3_);
               this.petTab.tabStrong.setType(PetStrongTab.TYPE_APSTR,_loc3_);
         }
      }
      
      override protected function onremoveFromStage(param1:Event) : void
      {
         super.onremoveFromStage(param1);
         EventManager.getInstance().removeEventListener(EventManager.ITEM_DATAS_CHANGED,this.itemDataChangedHandler);
      }
      
      public function selectedPet(param1:Number) : void
      {
         if(this._isDestroy || !this._isCreate)
         {
            return;
         }
         if(this._petMananger.currentPet != param1)
         {
            if(this.petTab)
            {
               this.petTab.clearLayerTimeOut();
            }
         }
         this._petMananger.currentPet = param1;
         var _loc2_:CocoPet = this._petMananger.getPetData(param1);
         if(!_loc2_)
         {
            this.destroy();
            this._petMananger.currentPet = 0;
            return;
         }
         this._btnHide.enabled = this._btnGive.enabled = this._btnShow.enabled = this._btnDel.enabled = true;
         if(this._promptDesc)
         {
            this._promptDesc.visible = false;
         }
         var _loc3_:PetAddValue = new PetAddValue(_loc2_);
         this.updateUI(_loc3_);
         this.updateStudyWindow(_loc3_);
         CallaterManager.callater(this.setPetMovie,_loc2_.petSkin);
      }
      
      private function updateStudyWindow(param1:PetAddValue) : void
      {
         if(this._isDestroy || !this._isCreate)
         {
            return;
         }
         this.createStudyWindow();
         this.petTab.update(param1);
      }
      
      private function __conChangeName(param1:String) : void
      {
         if(param1 == null)
         {
            return;
         }
         if(param1 == "")
         {
            MDialog.showMessageDialog(CN.PETWINDOW_CHANGE_NAME_OPERATION_PROMPT_1,PopUpMananger.stage);
         }
         else
         {
            Client.getInstance().requestPetChangeName(this._petMananger.currentPet,param1);
         }
      }
      
      private function updateCurrentEquip(param1:Array) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:CocoEquip = null;
         var _loc5_:SimpleItemCell = null;
         if(this._isDestroy || !this._isCreate)
         {
            return;
         }
         this.equip1.itemData = null;
         this.equip2.itemData = null;
         this.equip3.itemData = null;
         this.equip4.itemData = null;
         this.equip5.itemData = null;
         if(param1)
         {
            _loc2_ = int(param1.length);
            _loc3_ = 0;
            while(_loc3_ < _loc2_)
            {
               _loc4_ = param1[_loc3_];
               _loc5_ = this.getEquipCell(_loc4_.position);
               if(_loc5_)
               {
                  _loc5_.itemData = ItemFactory.IItem2ItemData(_loc4_);
               }
               _loc3_++;
            }
         }
      }
      
      private function getText(param1:String, param2:uint, param3:Number, param4:Number) : TextArea2
      {
         var _loc5_:TextArea2 = new TextArea2(param2);
         _loc5_.leading = 2;
         _loc5_.paddingH = _loc5_.paddingV = 0;
         _loc5_.setSize(param3,param4);
         _loc5_.hasGlow = true;
         _loc5_.type = TextFieldType.DYNAMIC;
         _loc5_.htmlText = param1;
         return _loc5_;
      }
      
      private function initUI() : void
      {
         this._txtNum = new MGlowLabel();
         this._txtNum.text = CN.PETWINDOW_XIE_DAI_SHU_LIANG + "?";
         this._txtNum.adjustContent = false;
         this._txtNum.width = 160;
         this._txtNum.x = 22;
         this._txtNum.y = this._leftUpSkin.y + UIConfig.BORDER_GAP - 4;
         this._txtNum.color = 16777215;
         this._txtNum.align = "center";
         this._list = new List();
         this._list.width = this._leftUpSkin.width - 9;
         this._list.height = 110;
         this._list.rowHeight = 22;
         this._list.setStyle("cellRenderer",PetItemRenderer);
         this.addChild(this._txtNum);
         this.addChild(this._list);
         this._list.x = this._leftUpSkin.x + 2;
         this._list.y = this._txtNum.y + this._txtNum.height + 1;
         this._attribute = new Sprite();
         this._attribute.x = this._leftdownSkin.x + UIConfig.BORDER_GAP;
         this._attribute.y = this._leftdownSkin.y + UIConfig.BORDER_GAP;
         this.addChild(this._attribute);
         this._barMengHuan = new MBarExpF();
         this._barMengHuan.showTitle = false;
         this._barMengHuan.width = 114;
         this._barMengHuan.x = 250 - 45;
         this._barMengHuan.y = 130;
         this.addChild(this._barMengHuan);
         this._labName = new TextTip(CN.PETWINDOW_NAME,"",30,"#c79978",false,false);
         this._labChangeName = new TextTip(CN.PETWINDOW_CHANGE_NAME,"",30,"#c79978",true,false);
         this._labChangeName.visible = true;
         this._labLevel = new TextTip(CN.PETWINDOW_LEVEL,CN.PETWINDOW_LEVEL_DESC,30,"#c79978",false,false);
         this._labAptitude = new TextTip(CN.PETWINDOW_PINGJI,"",30,"#c79978",true,false);
         this._labAptitude.buttonMode = true;
         this._labAptitude.addEventListener(MouseEvent.CLICK,this.onOpenStudyWindow);
         this._labChangeName.buttonMode = true;
         this._labChangeName.addEventListener(MouseEvent.CLICK,this.onOpenStudyWindow);
         this._labSavvy = new TextTip(CN.PETWINDOW_WU_XING,CN.PETWINDOW_WU_XING_DESC,30,"#c79978",true,false);
         this._labMoney = new TextTip(CN.PETWINDOW_PRICE,CN.PETWINDOW_PRICE_DESC,30,"#c79978",false,false);
         this._labSavvy.buttonMode = true;
         this._labSavvy.addEventListener(MouseEvent.CLICK,this.onOpenStudyWindow);
         this.addChild(this._labName);
         this.addChild(this._labAptitude);
         this.addChild(this._labSavvy);
         this.addChild(this._labLevel);
         this.addChild(this._labMoney);
         this.addChild(this._labChangeName);
         this._labName.x = 200;
         this._labName.y = 150;
         this._labAptitude.x = this._labName.x;
         this._labAptitude.y = this._labName.y + this._labName.height;
         this._labLevel.x = 355;
         this._labLevel.y = this._labName.y;
         this._labMoney.x = this._labLevel.x;
         this._labMoney.y = this._labAptitude.y;
         this._labSavvy.x = 280;
         this._labSavvy.y = this._labMoney.y;
         this._labChangeName.x = 320;
         this._labChangeName.y = this._labName.y;
         this._txtName = new MGlowLabel();
         this._txtName.color = 16777215;
         this._txtName.width = 90;
         this._txtName.adjustContent = false;
         this._txtLeve = this.getText(" ",16777215,80,this._labName.height);
         this._txtAptitude = this.getText(" ",16777215,30,this._labName.height);
         this._txtSavvy = this.getText(" ",16777215,30,this._labName.height);
         this._txtMoney = this.getText(" ",16777215,50,this._labName.height);
         this.addChild(this._txtName);
         this.addChild(this._txtLeve);
         this.addChild(this._txtAptitude);
         this.addChild(this._txtSavvy);
         this.addChild(this._txtMoney);
         this._txtName.x = this._labName.x + this._labName.width + 5;
         this._txtName.y = this._labName.y - 2;
         this._txtLeve.x = this._labLevel.x + this._labLevel.width + 5;
         this._txtLeve.y = this._labName.y;
         this._txtAptitude.x = this._labAptitude.x + this._labAptitude.width + 5;
         this._txtAptitude.y = this._labAptitude.y;
         this._txtSavvy.x = this._labSavvy.x + this._labSavvy.width + 5;
         this._txtSavvy.y = this._labSavvy.y;
         this._txtMoney.x = this._labMoney.x + this._labMoney.width + 5;
         this._txtMoney.y = this._labMoney.y;
         this._btnHide = new MButtonF();
         this._btnHide.text = CN.PETWINDOW_FUSHEN_BTN_NAME;
         this._btnGive = new MButtonF();
         this._btnGive.text = CN.PETWINDOW_XUNYANG_BTN_NAME;
         this._btnShow = new MButtonF();
         this._btnShow.text = CN.PETWINDOW_CHUZHAN_BTN_NAME;
         this._btnDel = new MButtonF();
         this._btnDel.text = CN.PETWINDOW_FANGSHENG_BTN_NAME;
         this._btnHide.width = this._btnGive.width = this._btnShow.width = this._btnDel.width = UIConfig.btn_width_two;
         this._btnHide.addEventListener(MouseEvent.CLICK,this.onClickHand,false,0,true);
         this._btnGive.addEventListener(MouseEvent.CLICK,this.onClickHand,false,0,true);
         this._btnShow.addEventListener(MouseEvent.CLICK,this.onClickHand,false,0,true);
         this._btnDel.addEventListener(MouseEvent.CLICK,this.onClickHand,false,0,true);
         this._btnHide.isDelay = this._btnGive.isDelay = this._btnShow.isDelay = true;
         this._tips.push(MToolTipText.createToolTip(API.stage,this._btnHide,CN.PETWINDOW_FUSHEN_TIP));
         this._tips.push(MToolTipText.createToolTip(API.stage,this._btnGive,CN.PETWINDOW_XUNYANG_TIP));
         this._tips.push(MToolTipText.createToolTip(API.stage,this._btnShow,CN.PETWINDOW_CHUZHAN_TIP));
         this._tips.push(MToolTipText.createToolTip(API.stage,this._btnDel,CN.PETWINDOW_FANGSHENG_TIP));
         this.addChild(this._btnHide);
         this.addChild(this._btnGive);
         this.addChild(this._btnShow);
         this.addChild(this._btnDel);
         this._btnHide.x = 200;
         this._btnHide.y = 190;
         this._btnGive.x = this._btnHide.x + this._btnHide.width + 20;
         this._btnShow.x = this._btnGive.x + this._btnGive.width + 20;
         this._btnDel.x = this._btnShow.x + this._btnShow.width + 20;
         this._btnGive.y = this._btnShow.y = this._btnDel.y = this._btnHide.y;
         this._labExp = new TextTip(CN.PETWINDOW_EXP,CN.PETWINDOW_EXP_DESC,50,"#c79978",false,false);
         this._labApAtk = new TextTip(CN.PETWINDOW_GONGJIQIANLI,CN.PETWINDOW_GONGJIQIANLI_TIP,58,"#01a408",true,false);
         this._labApDef = new TextTip(CN.PETWINDOW_FANGYUQIANLI,CN.PETWINDOW_FANGYUQIANLI_TIP,58,"#01a408",true,false);
         this._labApDex = new TextTip(CN.PETWINDOW_LINGQIAOQIANLI,CN.PETWINDOW_LINGQIAOQIANLI_TIP,58,"#01a408",true,false);
         this._labApStr = new TextTip(CN.PETWINDOW_JIANSHENQIANLI,CN.PETWINDOW_JIANSHENQIANLI_TIP,58,"#01a408",true,false);
         this._labApAtk.buttonMode = this._labApDef.buttonMode = this._labApDex.buttonMode = this._labApStr.buttonMode = true;
         this._labApAtk.addEventListener(MouseEvent.CLICK,this.onOpenStudyWindow,false,0,true);
         this._labApDef.addEventListener(MouseEvent.CLICK,this.onOpenStudyWindow,false,0,true);
         this._labApDex.addEventListener(MouseEvent.CLICK,this.onOpenStudyWindow,false,0,true);
         this._labApStr.addEventListener(MouseEvent.CLICK,this.onOpenStudyWindow,false,0,true);
         this._barExp = new MBarExpF();
         this._barApAtk = new MBarExpF();
         this._barApDef = new MBarExpF();
         this._barApDex = new MBarExpF();
         this._barApStr = new MBarExpF();
         this._barExp.showTitle = false;
         this._barApAtk.showTitle = false;
         this._barApDef.showTitle = false;
         this._barApDex.showTitle = false;
         this._barApStr.showTitle = false;
         this._barExp.width = this._barApAtk.width = this._barApDef.width = this._barApDex.width = this._barApStr.width = 168;
         this.addChild(this._barExp);
         this.addChild(this._barApAtk);
         this.addChild(this._barApDef);
         this.addChild(this._barApDex);
         this.addChild(this._barApStr);
         this.addChild(this._labExp);
         this.addChild(this._labApAtk);
         this.addChild(this._labApDef);
         this.addChild(this._labApDex);
         this.addChild(this._labApStr);
         this._labExp.x = 198;
         this._labExp.y = 224;
         this._labApAtk.x = this._labApDef.x = this._labApDex.x = this._labApStr.x = this._labExp.x;
         this._labApAtk.y = 272;
         this._labApDef.y = this._labApAtk.y + this._labApAtk.height;
         this._labApDex.y = this._labApDef.y + this._labApDef.height;
         this._labApStr.y = this._labApDex.y + this._labApDex.height;
         this._barExp.label.text = this._barApStr.label.text = this._barApAtk.label.text = this._barApDef.label.text = this._barApDex.label.text = "";
         this._barExp.x = this._barApStr.x = this._barApAtk.x = this._barApDef.x = this._barApDex.x = 210;
         this._barExp.y = this._labExp.y;
         this._barApAtk.y = this._labApAtk.y;
         this._barApDef.y = this._labApDef.y;
         this._barApDex.y = this._labApDex.y;
         this._barApStr.y = this._labApStr.y;
         this._bmpMax = BaseUtil.getLabel2(LangUtilUI.get("UI_10"),90) as Sprite;
         this._bmpMax.x = 196;
         this._bmpMax.y = 257;
         this.addChild(this._bmpMax);
         this._txtMax = new MGlowLabel();
         this._txtMax.color = 14931841;
         this._txtMax.bold = true;
         this._txtMax.x = 286;
         this._txtMax.y = 255;
         this.addChild(this._txtMax);
         this._isCreate = true;
      }
      
      private function itemDataChangedHandler(param1:Event) : void
      {
         if(this.petTab)
         {
            this.petTab.updateItemData();
         }
      }
      
      private function initWindowUI() : void
      {
         title = CN.PET;
         this._bg = new MYellow_background();
         this._bg.x = UIConfig.BORDER_GAP;
         this._bg.y = 27 + UIConfig.BORDER_GAP;
         this._bg.width = _width - UIConfig.BORDER_GAP * 2;
         this._bg.height = _height - UIConfig.BORDER_GAP * 2 - 27;
         this.addChild(this._bg);
      }
      
      private function redrawUI() : void
      {
         this.selectedPet(this._petMananger.currentPet);
      }
      
      public function updateShouLanList() : void
      {
         var _loc5_:Boolean = false;
         if(this._isDestroy || !this._isCreate)
         {
            return;
         }
         var _loc1_:Array = this._petMananger.getList();
         this._txtNum.text = CN.PETWINDOW_XIE_DAI_SHU_LIANG + _loc1_.length + "/" + PetDataManage.curSoltNum;
         var _loc2_:DataProvider = new DataProvider();
         var _loc3_:int = -1;
         var _loc4_:int = 0;
         while(_loc4_ < _loc1_.length)
         {
            _loc5_ = PetManager.getInstance().isWeiShouPet(CocoPet(_loc1_[_loc4_]).itemId);
            if(CocoPet(_loc1_[_loc4_]).uniqueId == this._petMananger.currentPet)
            {
               _loc3_ = _loc4_;
            }
            _loc2_.addItem({
               "name":PetAddValue.getPetDetailName(CocoPet(_loc1_[_loc4_])),
               "level":CocoPet(_loc1_[_loc4_]).level,
               "id":CocoPet(_loc1_[_loc4_]).uniqueId,
               "status":CocoPet(_loc1_[_loc4_]).status,
               "aptitude":CocoPet(_loc1_[_loc4_]).aptitude,
               "isWeiShou":_loc5_
            });
            _loc4_++;
         }
         while(_loc4_ < MaxSolt)
         {
            if(_loc4_ >= PetDataManage.curSoltNum)
            {
               _loc2_.addItem({
                  "name":CN.PETWINDOW_KUO_ZHAN_SHOU_LAN,
                  "level":0,
                  "id":0
               });
               break;
            }
            _loc2_.addItem({
               "name":CN.PETWINDOW_KONG_XIAN_SHOU_LAN,
               "level":0,
               "id":0
            });
            _loc4_++;
         }
         this._list.dataProvider = _loc2_;
         this._list.selectedIndex = _loc3_;
      }
      
      private function setPetMovie(param1:int) : void
      {
         if(this._isDestroy || !this._isCreate)
         {
            return;
         }
         if(this._petMovie)
         {
            this._petMovie.destroy();
            API.customHander.removeTick(this._petMovie);
            this._petMovie = null;
         }
         this._petMovie = new PetSprite(this);
         this._petMovie.skin = param1;
         this._petMovie.setAction(ActionPet.stand0);
         this._petMovie.render();
         this._petMovie.play();
         this._petMovie.mouseEnabled = this._petMovie.mouseChildren = false;
         this.addChild(this._petMovie);
         this._petMovie.x = 305;
         this._petMovie.y = 120;
         if(PetManager.getInstance().isWeiShouPet(param1))
         {
            this._petMovie.scaleX = 0.5;
            this._petMovie.scaleY = 0.5;
         }
         API.customHander.addTick(this._petMovie);
      }
      
      public function get currentPet() : Number
      {
         return this._petMananger.currentPet;
      }
      
      private function initPet() : void
      {
         var _loc2_:CocoPet = null;
         var _loc1_:Array = this._petMananger.getList();
         if((this._petMananger.currentPet == 0 || this._petMananger.getPetData(this._petMananger.currentPet) == null) && _loc1_.length > 0)
         {
            _loc2_ = CocoPet(_loc1_[0]);
            this._petMananger.currentPet = _loc2_.uniqueId;
         }
      }
      
      public function updateCurPet(param1:Number) : void
      {
         CallaterManager.callater(this.redrawUI);
      }
      
      private function getEquipCell(param1:int) : SimpleItemCell
      {
         switch(param1)
         {
            case EquipmentPosition.PetA:
               return this.equip1;
            case EquipmentPosition.PetB:
               return this.equip4;
            case EquipmentPosition.PetC:
               return this.equip3;
            case EquipmentPosition.PetD:
               return this.equip2;
            case EquipmentPosition.PetE:
               return this.equip5;
            default:
               return null;
         }
      }
      
      private function setPetSkills(param1:Array) : void
      {
         var _loc3_:SkillCell = null;
         var _loc4_:SkillInfo = null;
         var _loc5_:Object = null;
         if(this._isDestroy || !this._isCreate)
         {
            return;
         }
         if(!this._iocnArr)
         {
            return;
         }
         var _loc2_:int = 0;
         while(_loc2_ < this._iocnArr.length)
         {
            _loc3_ = this._iocnArr[_loc2_];
            _loc4_ = param1[_loc2_];
            if(_loc4_)
            {
               _loc5_ = DataCenter.getInstance().createPetSkillObject(_loc4_.id,_loc4_.skillLevel);
               _loc3_.setCellPetValue(_loc5_);
            }
            else
            {
               _loc3_.removeData();
            }
            _loc2_++;
         }
      }
   }
}

import com.mxw.common.gameCommon.language.CN;
import com.mxw.uifl.base.controls.MGlowLabel;
import com.mxw.uifl.base.controls.MLabel;
import com.mxw.uifl.controls.pet.TextTip;
import flash.display.Sprite;

class TextThree extends Sprite
{
   
   private var _txtMid:MLabel;
   
   private var _txtLeft:TextTip;
   
   private var _txtRight:TextTip;
   
   public function TextThree(param1:String, param2:int, param3:int, param4:String)
   {
      super();
      this._txtLeft = new TextTip(param1,CN.replaceString(CN.PETWINDOW_COMMON_TIP,param4),90,"#ff6305");
      this.addChild(this._txtLeft);
      this._txtMid = new MGlowLabel();
      this._txtMid.adjustContent = false;
      this._txtMid.color = 16737029;
      this._txtMid.width = 36;
      this._txtMid.text = param2.toString();
      this._txtMid.y = -2;
      this.addChild(this._txtMid);
      this._txtRight = new TextTip("+" + param3,CN.PETWINDOW_LVSE_PROP_TIP,36,"#007e06");
      this.addChild(this._txtRight);
      this._txtMid.x = 90;
      this._txtRight.x = 130;
      this._txtMid.height = this._txtLeft.height = this._txtRight.height;
   }
}
