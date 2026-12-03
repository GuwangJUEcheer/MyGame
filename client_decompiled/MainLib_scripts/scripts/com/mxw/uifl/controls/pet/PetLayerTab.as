package com.mxw.uifl.controls.pet
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.LangUtilUI;
   import com.mxw.common.tools.PicTool;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.enums.PetAptitude;
   import com.mxw.game.client.Client;
   import com.mxw.roles.avatar.PetSprite;
   import com.mxw.roles.data.PetAddValue;
   import com.mxw.roles.enums.ActionPet;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MCheckBox;
   import com.mxw.uifl.base.controls.MPromptWindow;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.controls.equip.ItemCaiLiaoBox;
   import com.mxw.uifl.controls.kuafu.KuaFuManager;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.utils.clearTimeout;
   import flash.utils.setTimeout;
   
   public class PetLayerTab extends Sprite
   {
      
      private var _textRadom:TextArea2;
      
      private var _text:TextArea2;
      
      private var _textRadomPrm:TextArea2;
      
      private var _textOpRadom:TextArea2;
      
      private var _barAdd:MBarExpF;
      
      private var _petMovie:PetSprite;
      
      private var _petData:PetAddValue;
      
      private var _textOpMoney:TextArea2;
      
      private var _callId:int;
      
      private var _line1:Sprite;
      
      private var _line2:Sprite;
      
      private var _line3:Sprite;
      
      private var _line4:Sprite;
      
      private var _line5:Sprite;
      
      private var _btnAdd:MButton3;
      
      private var _petBg:Sprite;
      
      private var _failCheckBox:MCheckBox;
      
      private var _textPath:TextArea2;
      
      private var _checxBox:MCheckBox;
      
      private var _promptBtn:MButton3;
      
      private var _cellRight:ItemCaiLiaoBox;
      
      private var _configure:Object;
      
      private var _cellLeft:ItemCaiLiaoBox;
      
      private var _textPrm:TextArea2;
      
      public function PetLayerTab()
      {
         super();
         this.initUI();
      }
      
      private function clickPromptBtnHandler(param1:MouseEvent) : void
      {
         MPromptWindow.popupTextWindow(CN.PETLAYERTAB_JIN_JIE_PROMPT_3[0],CN.PETLAYERTAB_JIN_JIE_PROMPT_3[1],CN.PETLAYERTAB_JIN_JIE_PROMPT_3[2],CN.PETLAYERTAB_JIN_JIE_PROMPT_3[3],null,CN.PETLAYERTAB_JIN_JIE_PROMPT_3[4],CN.PETLAYERTAB_JIN_JIE_PROMPT_3[5]);
      }
      
      private function updateUserCfg(param1:MouseEvent) : void
      {
         UIConfig.userCfg.petJie.useJiYiFu = this._checxBox.selected;
      }
      
      private function getMoney() : String
      {
         if(this._configure)
         {
            return CN.replaceString(CN.PETLAYERTAB_JIN_JIE_MONEY_PROMPT,this._configure.needMoney <= API.dataCenter.cocoNuts ? this._configure.needMoney : "<font color=\'#ff0000\'>" + this._configure.needMoney + "</font>");
         }
         return CN.replaceString(CN.PETLAYERTAB_JIN_JIE_MONEY_PROMPT,"?");
      }
      
      private function goToLayer() : void
      {
         this.clearLayerTimeOut();
         this.onClickHand(null);
      }
      
      public function updateCells() : void
      {
         if(!this._configure)
         {
            return;
         }
         this._textOpMoney.htmlText = this.getMoney();
         var _loc1_:ItemData = ItemFactory.createSingleItem(this._configure.needItemId);
         _loc1_.count = this._configure.needItemCnt;
         var _loc2_:ItemData = ItemFactory.createSingleItem(this._configure.helpItemId);
         _loc2_.count = 1;
         this._cellLeft.itemCell.itemData = _loc1_;
         this._cellLeft.itemCell.label = _loc1_.count + "";
         this._cellRight.itemCell.itemData = _loc2_;
         this._cellRight.itemCell.label = _loc2_.count + "";
         var _loc3_:* = API.dataCenter.isBagExistItem(this._configure.needItemId) < this._configure.needItemCnt;
         var _loc4_:* = API.dataCenter.isBagExistItem(this._configure.helpItemId) < 1;
         this._cellLeft.applyGrayFilter(_loc3_);
         this._cellRight.applyGrayFilter(_loc4_);
      }
      
      public function clearLayerTimeOut() : void
      {
         clearTimeout(this._callId);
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
      
      private function clickFailBox(param1:Event) : void
      {
         if(!this._failCheckBox.selected)
         {
            clearTimeout(this._callId);
         }
      }
      
      private function initUI() : void
      {
         this._line1 = new LineHPicF();
         this._line2 = new LineHPicF();
         this._line3 = new LineHPicF();
         this._line4 = new LineHPicF();
         this._line5 = new LineHPicF();
         this._line1.width = this._line2.width = this._line3.width = this._line4.width = this._line5.width = 388;
         this._line1.y = 18;
         this._line2.y = 135;
         this._line3.y = 176;
         this._line4.y = 225;
         this._line5.y = 311;
         this.addChild(this._line1);
         this.addChild(this._line2);
         this.addChild(this._line3);
         this.addChild(this._line4);
         this.addChild(this._line5);
         this._text = this.getText(388,20,16777215);
         this._text.y -= 2;
         this.addChild(this._text);
         this._text.text = this.getNext();
         this._textPath = this.getText(155,100,0);
         this._textPath.leading = 4;
         this.addChild(this._textPath);
         this._textPath.htmlText = CN.PETLAYERTAB_JIN_JIE_TI_SHI;
         this._textPrm = this.getText(388,35,15763712);
         this.addChild(this._textPrm);
         this._textPrm.text = CN.PETLAYERTAB_JIN_JIE_CAO_ZUO_PRPMPT;
         this._textRadom = this.getText(124,20,16777215);
         this.addChild(this._textRadom);
         this._textRadom.text = CN.PETLAYERTAB_JIN_JIE_ZHU_FU;
         this._textRadomPrm = this.getText(405,20,16777215);
         this.addChild(this._textRadomPrm);
         this._textOpMoney = this.getText(180,20,16777215);
         this._textOpRadom = this.getText(180,20,16777215);
         this.addChild(this._textOpMoney);
         this.addChild(this._textOpRadom);
         this._textPath.x = 236;
         this._textPath.y = 24;
         this._textPrm.y = 140;
         this._textRadom.y = 183;
         this._textRadomPrm.y = this._textRadom.y + 22;
         this._textOpMoney.x = 200;
         this._textOpMoney.y = 244;
         this._textOpRadom.x = this._textOpMoney.x;
         this._textOpRadom.y = 260;
         this._petBg = new PetPic_background();
         this._petBg.width = 220;
         this._petBg.height = 110;
         this.addChild(this._petBg);
         this._petBg.x = 7;
         this._petBg.y = 24;
         this._barAdd = new MBarExpF();
         this._barAdd.width = 168;
         this._barAdd.showTitle = false;
         this.addChild(this._barAdd);
         this._barAdd.x = 73;
         this._barAdd.y = this._textRadom.y;
         this._promptBtn = new MButtonF();
         this._promptBtn.isScale9Grid = true;
         this._promptBtn.text = CN.PETLAYERTAB_TI_SHI_BUTTON_NAME;
         this._promptBtn.x = this._barAdd.x + this._barAdd.width + 5;
         this._promptBtn.y = this._textRadom.y;
         addChild(this._promptBtn);
         this._promptBtn.addEventListener(MouseEvent.CLICK,this.clickPromptBtnHandler,false,0,true);
         this._btnAdd = new MButtonF();
         this._btnAdd.text = CN.PETLAYERTAB_KAS_SHI_TI_SHI_BUTTON_NAME;
         this._btnAdd.isDelay = true;
         this._btnAdd.isScale9Grid = true;
         this._btnAdd.addEventListener(MouseEvent.CLICK,this.onClickHand);
         this.addChild(this._btnAdd);
         this._btnAdd.x = 386 - this._btnAdd.width;
         this._btnAdd.y = 317;
         this._checxBox = new MCheckBoxF();
         this._checxBox.text = CN.PETLAYERTAB_CHENCK_BOX_NAME_1;
         this._checxBox.downTextColor = this._checxBox.overTextColor = this._checxBox.upTextColor;
         this._checxBox.isScale9Grid = false;
         this._checxBox.width = 211;
         this._checxBox.x = 180;
         this._checxBox.y = 285;
         this.addChild(this._checxBox);
         this._checxBox.selected = UIConfig.userCfg.petJie.useJiYiFu;
         this._checxBox.addEventListener(MouseEvent.CLICK,this.updateUserCfg,false,0,true);
         this._failCheckBox = new MCheckBoxF();
         this._failCheckBox.text = CN.PETLAYERTAB_CHENCK_BOX_NAME_2;
         this._failCheckBox.downTextColor = this._failCheckBox.overTextColor = this._failCheckBox.upTextColor;
         this._failCheckBox.x = this._btnAdd.x - this._failCheckBox.width - 10;
         this._failCheckBox.y = this._btnAdd.y;
         this.addChild(this._failCheckBox);
         this._failCheckBox.addEventListener(MouseEvent.CLICK,this.clickFailBox,false,0,true);
         this._cellLeft = new ItemCaiLiaoBox(true);
         this._cellRight = new ItemCaiLiaoBox(true);
         this._cellLeft.label.text = LangUtilUI.get("UI_44");
         this._cellRight.label.text = LangUtilUI.get("UI_43");
         this._cellLeft.setSize(45,88);
         this._cellRight.setSize(45,88);
         this._cellLeft.x = 16;
         this._cellRight.x = 92;
         this._cellRight.y = this._cellLeft.y = 224;
         this.addChild(this._cellLeft);
         this.addChild(this._cellRight);
      }
      
      public function update(param1:PetAddValue) : void
      {
         if(param1 == null)
         {
            return;
         }
         this._petData = param1;
         this._configure = this.getConfiure();
         if(!this._configure)
         {
            return;
         }
         this._textOpMoney.htmlText = this.getMoney();
         if(param1.jie > 4)
         {
            this._checxBox.y = 265;
            this._textOpRadom.text = " ";
            this._textRadomPrm.htmlText = CN.replaceString(CN.PETLAYERTAB_JIN_JIE_FAIL_PROMPT_1,this._configure.zhufu.reqZhuFu1,this._configure.zhufu.reqZhuFu2,this._configure.zhufu.reqZhuFu2);
         }
         else
         {
            this._textRadomPrm.htmlText = CN.PETLAYERTAB_JIN_JIE_FAIL_PROMPT_2;
            this._textOpRadom.text = this.getRadom();
            this._checxBox.y = 285;
         }
         this._text.text = this.getNext();
         this._barAdd.setData(this._petData.petData.zhufu,this._petData.totalZhuFu);
         if(this._petMovie)
         {
            if(this._petMovie.parent)
            {
               this.removeChild(this._petMovie);
            }
            API.customHander.removeTick(this._petMovie);
            this._petMovie = null;
         }
         this._petMovie = new PetSprite(this);
         if(this._configure.nextPetId != 0)
         {
            this._petMovie = new PetSprite(this);
            this._petMovie.skin = this._configure.nextPetId;
            this._petMovie.setAction(ActionPet.stand0);
            this._petMovie.render();
            this._petMovie.play();
            this.addChild(this._petMovie);
            this._petMovie.x = 120;
            this._petMovie.y = 120;
         }
         else
         {
            this._petMovie.skin = param1.petData.itemId;
         }
         this._petMovie.setAction(ActionPet.stand0);
         this._petMovie.render();
         this._petMovie.play();
         this._petMovie.mouseEnabled = this._petMovie.mouseChildren = false;
         this.addChild(this._petMovie);
         this._petMovie.x = 120;
         this._petMovie.y = 120;
         if(PetManager.getInstance().isWeiShouPet(this._petMovie.skin))
         {
            this._petMovie.scaleX = 0.5;
            this._petMovie.scaleY = 0.5;
         }
         API.customHander.addTick(this._petMovie);
         this.updateCells();
      }
      
      public function layerResult(param1:int) : void
      {
         if(param1 == 1)
         {
            this.clearLayerTimeOut();
         }
         else if(this._failCheckBox.selected && param1 == 0)
         {
            this._callId = setTimeout(this.goToLayer,900);
         }
      }
      
      private function getNext() : String
      {
         var _loc2_:Object = null;
         if(this._petData == null || this._configure == null)
         {
            return "";
         }
         var _loc1_:Object = PicTool.getPetObject(this._configure.nextPetId);
         if(_loc1_)
         {
            _loc2_ = ObjectAccessor.getFromObject(_loc1_,"info");
            return CN.replaceString(CN.PETLAYERTAB_CURRENT_PET_DESC_1,this._petData.detailName,_loc2_.name,PetAptitude.getApitudeName(this._petData.petData.aptitude));
         }
         return CN.replaceString(CN.PETLAYERTAB_CURRENT_PET_DESC_2,this._petData.detailName);
      }
      
      public function setPetZhu(param1:PetAddValue) : void
      {
         this._petData = param1;
         this._text.text = this.getNext();
         this._barAdd.setData(this._petData.petData.zhufu,this._petData.totalZhuFu);
      }
      
      private function onClickHand(param1:MouseEvent) : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         if(this._petData == null)
         {
            return;
         }
         if(this._configure.enable == 0 || this._configure.nextPetId == 0)
         {
            API.ui.addNotice(this._configure.nextPetId == 0 ? CN.PETLAYERTAB_JIN_JIE_PROMPT_1 : CN.PETLAYERTAB_JIN_JIE_PROMPT_2);
            return;
         }
         if(API.dataCenter.isBagExistItem(this._configure.needItemId) < this._configure.needItemCnt)
         {
            API.ui.addNotice(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_2[0],StringTool.getItemString(this._configure.needItemId)));
            return;
         }
         if(API.dataCenter.cocoNuts < this._configure.needMoney)
         {
            API.ui.addNotice(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_2[0],CN.EQUIP_STRENGTH_FAIL_PROMPT_2[1]));
            return;
         }
         if(this._checxBox.selected)
         {
            if(API.dataCenter.isBagExistItem(this._configure.helpItemId) < 1)
            {
               API.ui.addNotice(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_2[0],StringTool.getItemString(this._configure.helpItemId)));
               return;
            }
            Client.getInstance().requestEvolutionUp(this._petData.petData.uniqueId,1);
         }
         else
         {
            Client.getInstance().requestEvolutionUp(this._petData.petData.uniqueId,0);
         }
      }
      
      private function getConfiure() : Object
      {
         var _loc1_:Object = null;
         if(this._petData)
         {
            _loc1_ = PicTool.getPetObject(this._petData.petData.itemId);
            return ObjectAccessor.getFromObject(_loc1_,["info","evolution"]);
         }
         return null;
      }
      
      public function destroy() : void
      {
         this.clearLayerTimeOut();
         this._cellLeft.destroy();
         this._cellRight.destroy();
         if(this._petMovie)
         {
            if(this._petMovie.parent)
            {
               this.removeChild(this._petMovie);
            }
            API.customHander.removeTick(this._petMovie);
            this._petMovie = null;
         }
         while(numChildren > 0)
         {
            removeChildAt(0);
         }
      }
      
      private function getRadom() : String
      {
         if(this._configure)
         {
            return CN.replaceString(CN.PETLAYERTAB_JIN_JIE_SUCCESS_PROMPT,this._configure.probability + "%");
         }
         return CN.replaceString(CN.PETLAYERTAB_JIN_JIE_SUCCESS_PROMPT,"?");
      }
   }
}

