package com.mxw.uifl.controls.jingMai
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.display.ByteArrayImage;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.FormItem2;
   import com.mxw.uifl.base.controls.MBar;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MCheckBox;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.events.CashShopWindowEvent;
   import flash.display.DisplayObject;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.utils.clearTimeout;
   import flash.utils.setTimeout;
   
   public class ThroughShouLiJianWindow extends UIWindow
   {
      
      private var _master:int;
      
      private var _tuPoLabel:MLabel;
      
      private var _level:int;
      
      private var _needLabel:MLabel;
      
      private var _pingjiField:FormItem2;
      
      private var _jingHuaField:FormItem2;
      
      private var _tuPoBtn:MButton3;
      
      private var _itemField:FormItem2;
      
      private var _tuPoNameField:FormItem2;
      
      private var _gouMaiBtn:MButton3;
      
      private var _nameField:FormItem2;
      
      private var _callId:int;
      
      private var _moneyField:FormItem2;
      
      private var _itemData:ItemData;
      
      private var _hasNextStage:Boolean;
      
      private var _xinYunLabel:MLabel;
      
      private var _failCheckBox:MCheckBox;
      
      private var _ratioLabel:MLabel;
      
      private var _textField:TextArea2;
      
      private var _toPoPingjiField:FormItem2;
      
      private var _xinYunBar:MBar;
      
      private var _configure:Object;
      
      private var _shouliJian2:ByteArrayImage;
      
      private var _shouliJianSkin2:DisplayObject;
      
      private var _shouliJian1:ByteArrayImage;
      
      private var _ratioBar:MBar;
      
      private var _shouliJianSkin1:DisplayObject;
      
      private var _levelField:FormItem2;
      
      private var _stage:int;
      
      public function ThroughShouLiJianWindow()
      {
         super(434,341,true);
         title = CN.JINGMAI_PANE1_TUPO_PINGJING;
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         super.onCloseBtnClick(param1);
         EventManager.removeEventListener(EventManager.ITEM_DATAS_CHANGED,this.itemDataChangedHandler);
      }
      
      public function updateView(param1:int, param2:int, param3:int) : void
      {
         var _loc5_:Object = null;
         var _loc6_:Object = null;
         if(this._stage == param1)
         {
            return;
         }
         this._stage = param1;
         this._level = param2;
         this._master = param3;
         var _loc4_:Object = JingMaiSource.getInstance().getShouLiJianConfigure(param1);
         if(_loc4_)
         {
            this._nameField.contentText = _loc4_.name;
            this._pingjiField.contentText = param1 + CN.SHOULIJIAN_PANEL_JIE;
            this._levelField.contentText = param2 + "/" + JingMaiSource.getInstance().getMaxShouLiJianLevel(param1) + LangUtil.get("QUEST_ITEMHAND_PETCELL");
            this._tuPoBtn.enabled = true;
            _loc5_ = JingMaiSource.getInstance().getShouLiJianSkin(param1,param2);
            if(Boolean(this._shouliJian1) && Boolean(this._shouliJian1.parent))
            {
               removeChild(this._shouliJian1);
            }
            if(_loc5_)
            {
               if(!this._shouliJian1)
               {
                  this._shouliJian1 = new ByteArrayImage();
                  this._shouliJian1.x = this._shouliJianSkin1.x + 5;
                  this._shouliJian1.y = this._shouliJianSkin1.y + 5;
               }
               this._shouliJian1.data = _loc5_.value;
               addChild(this._shouliJian1);
            }
            this._configure = JingMaiSource.getInstance().getShouLiJianConfigure(param1 + 1);
            if(this._configure)
            {
               this._tuPoNameField.contentText = this._configure.name;
               this._toPoPingjiField.contentText = param1 + 1 + CN.SHOULIJIAN_PANEL_JIE;
               this._hasNextStage = true;
               this._textField.htmlText = CN.replaceString(CN.THROUGH_SHOULIJIAN_WINDOW_SAY,this._configure.stageUp.zhufu_min,this._configure.stageUp.zhufu_max);
               _loc6_ = JingMaiSource.getInstance().getShouLiJianSkin(param1 + 1,JingMaiSource.getInstance().getMaxShouLiJianLevel(param1) + 1);
               if(Boolean(this._shouliJian2) && Boolean(this._shouliJian2.parent))
               {
                  removeChild(this._shouliJian2);
               }
               if(_loc6_)
               {
                  if(!this._shouliJian2)
                  {
                     this._shouliJian2 = new ByteArrayImage();
                     this._shouliJian2.x = this._shouliJianSkin2.x + 5;
                     this._shouliJian2.y = this._shouliJianSkin2.y + 5;
                  }
                  this._shouliJian2.data = _loc6_.value;
                  addChild(this._shouliJian2);
               }
            }
            else
            {
               if(Boolean(this._shouliJian2) && Boolean(this._shouliJian2.parent))
               {
                  removeChild(this._shouliJian2);
               }
               this._tuPoNameField.contentText = " ";
               this._toPoPingjiField.contentText = " ";
               this._hasNextStage = false;
            }
         }
         else
         {
            if(Boolean(this._shouliJian1) && Boolean(this._shouliJian1.parent))
            {
               removeChild(this._shouliJian1);
            }
            this._textField.htmlText = " ";
            this._nameField.contentText = " ";
            this._pingjiField.contentText = " ";
            this._levelField.contentText = " ";
            this._tuPoBtn.enabled = false;
         }
         this.itemDataChangedHandler(null);
         this.updateXingYunValue(JingMaiSource.getInstance().shouLiJianXingYunValue);
      }
      
      private function toPoHandler(param1:MouseEvent) : void
      {
         var _loc2_:Object = null;
         if(this._configure)
         {
            _loc2_ = this._configure.stageUp;
            if(_loc2_)
            {
               if(JingMaiSource.getInstance().isShouLiJianFull == false)
               {
                  API.ui.addNotice(CN.THROUGH_SHOULIJIAN_NOTICE_1);
                  return;
               }
               if(_loc2_.needMoney > API.dataCenter.cocoNuts)
               {
                  API.ui.addNotice(CN.UNION_QUITE_SORRY_NOT_COIN_YOU);
                  return;
               }
               if(_loc2_.needZq > API.dataCenter.stats.zq)
               {
                  API.ui.addNotice(CN.replaceString(CN.EQUIP_STRENGTH_FAIL_PROMPT_2[0],CN.EQUIP_STRENGTH_FAIL_PROMPT_2[2]));
                  return;
               }
               if(_loc2_.needItemCnt > API.dataCenter.isBagExistItem(this._itemData.id))
               {
                  if(!_loc2_.hasOwnProperty("fakeItemId") || API.dataCenter.isBagExistItem(_loc2_.fakeItemId) < 1)
                  {
                     API.ui.addNotice(CN.replaceString(CN.CHONG_MAI_WINDOW_SORRY_WUPIN_BUGOU,this._itemData.name));
                     return;
                  }
               }
               API.client.requestAnQi_StageUp();
            }
         }
         else
         {
            API.ui.addNotice(CN.THROUGH_SHOULIJIAN_NOTICE_2);
         }
      }
      
      override protected function createChildren() : void
      {
         var _loc1_:DisplayObject = null;
         var _loc2_:DisplayObject = null;
         var _loc3_:DisplayObject = null;
         var _loc4_:DisplayObject = null;
         super.createChildren();
         this._shouliJianSkin1 = new UISwfMovieClipAgent("UISwf_ShouLiJian_ShouLiJianCellSkin",true).mcIgnoreLoading;
         this._shouliJianSkin1.x = _contentBg.x + UIConfig.BORDER_GAP;
         this._shouliJianSkin1.y = _contentBg.y + UIConfig.BORDER_GAP;
         addChild(this._shouliJianSkin1);
         this._shouliJianSkin2 = new UISwfMovieClipAgent("UISwf_ShouLiJian_ShouLiJianCellSkin",true).mcIgnoreLoading;
         this._shouliJianSkin2.x = this._shouliJianSkin1.x;
         this._shouliJianSkin2.y = this._shouliJianSkin1.y + 122 + 21;
         addChild(this._shouliJianSkin2);
         _loc1_ = new SkillArrow1();
         _loc1_.height = 50;
         _loc1_.x = this._shouliJianSkin1.x + (122 - _loc1_.width) / 2;
         _loc1_.y = this._shouliJianSkin1.y + 122 - 19;
         addChild(_loc1_);
         _loc2_ = new MPane_background();
         _loc2_.x = this._shouliJianSkin1.x + 122;
         _loc2_.y = this._shouliJianSkin1.y;
         _loc2_.width = _contentBg.width - 122 - UIConfig.BORDER_GAP * 2;
         _loc2_.height = 118;
         addChild(_loc2_);
         _loc3_ = new MPane_background();
         _loc3_.x = _loc2_.x;
         _loc3_.y = _loc2_.y + _loc2_.height + 2;
         _loc3_.width = _loc2_.width;
         _loc3_.height = 143;
         addChild(_loc3_);
         this._nameField = BaseUtil.getFormItem(CN.SHOULIJIAN_PANEL_JIAN_NAME,[16748800,16777215],[74,78]);
         this._nameField.x = _loc2_.x + UIConfig.BORDER_GAP;
         this._nameField.y = _loc2_.y + 2;
         addChild(this._nameField);
         this._pingjiField = BaseUtil.getFormItem(CN.SHOULIJIAN_PANEL_PIN_JIE,[16748800,16777215],[74,40]);
         this._pingjiField.x = this._nameField.x + this._nameField.width + 2;
         this._pingjiField.y = this._nameField.y;
         addChild(this._pingjiField);
         this._levelField = BaseUtil.getFormItem(CN.SHOU_LI_JIAN_TISHENG_WINDOW_LEVEL,[16748800,16777215],[74,140]);
         this._levelField.x = this._nameField.x;
         this._levelField.y = this._nameField.y + this._nameField.height + 4;
         addChild(this._levelField);
         _loc4_ = new LineHPicF();
         _loc4_.width = _loc2_.width - 6;
         _loc4_.x = _loc2_.x + 3;
         _loc4_.y = this._levelField.y + this._levelField.height + 2;
         addChild(_loc4_);
         this._textField = new TextArea2(UIConfig.UI_BLUE);
         this._textField.paddingH = 0;
         this._textField.setPosition(this._nameField.x,_loc4_.y + 2);
         this._textField.setSize(_loc2_.width - UIConfig.BORDER_GAP,68);
         addChild(this._textField);
         this._textField.leading = 4;
         this._needLabel = BaseUtil.getLabel(CN.THROUGH_SHOULIJIAN_WINDOW_BENCI_XUYAO,UIConfig.UI_ORANGE);
         this._needLabel.adjustContent = false;
         this._needLabel.width = 160;
         this._needLabel.setPosition(this._nameField.x,_loc3_.y + 4);
         addChild(this._needLabel);
         this._ratioLabel = BaseUtil.getLabel(CN.THROUGH_SHOULIJIAN_WINDOW_BENCI_CHENGGONGLV,UIConfig.UI_ORANGE);
         this._ratioLabel.adjustContent = false;
         this._ratioLabel.width = 112;
         this._ratioLabel.setPosition(this._needLabel.x + this._needLabel.width,this._needLabel.y);
         addChild(this._ratioLabel);
         this._moneyField = BaseUtil.getFormItem(CN.THROUGH_SHOULIJIAN_WINDOW_MONEY,[16777215,65280],[74,80],false);
         this._moneyField.x = this._nameField.x;
         this._moneyField.y = this._needLabel.y + this._needLabel.height;
         addChild(this._moneyField);
         this._jingHuaField = BaseUtil.getFormItem(CN.THROUGH_SHOULIJIAN_WINDOW_JINGHUA,[16777215,65280],[74,80],false);
         this._jingHuaField.x = this._nameField.x;
         this._jingHuaField.y = this._moneyField.y + this._moneyField.height + 4;
         addChild(this._jingHuaField);
         this._itemField = BaseUtil.getFormItem(CN.THROUGH_SHOULIJIAN_WINDOW_ITEM,[16777215,65280],[74,80],false);
         this._itemField.x = this._nameField.x;
         this._itemField.y = this._jingHuaField.y + this._jingHuaField.height + 4;
         addChild(this._itemField);
         this._ratioBar = new MBarExpF();
         this._ratioBar.showTitle = false;
         this._ratioBar.x = this._ratioLabel.x - 42;
         this._ratioBar.y = this._ratioLabel.y + this._ratioLabel.height;
         this._ratioBar.width = 100;
         addChild(this._ratioBar);
         this._xinYunLabel = BaseUtil.getLabel(CN.THROUGH_SHOULIJIAN_BENCI_XINGYUNZHI,UIConfig.UI_ORANGE);
         this._xinYunLabel.adjustContent = false;
         this._xinYunLabel.width = 112;
         this._xinYunLabel.setPosition(this._ratioLabel.x,this._ratioBar.y + this._ratioBar.height + 10);
         addChild(this._xinYunLabel);
         this._xinYunBar = new MBarExpF();
         this._xinYunBar.showTitle = false;
         this._xinYunBar.x = this._ratioBar.x;
         this._xinYunBar.width = 100;
         this._xinYunBar.y = this._xinYunLabel.y + this._xinYunLabel.height;
         addChild(this._xinYunBar);
         var _loc5_:DisplayObject = new LineHPicF();
         _loc5_.width = _loc4_.width;
         _loc5_.x = _loc4_.x;
         _loc5_.y = this._itemField.y + this._itemField.height + 3;
         addChild(_loc5_);
         this._tuPoLabel = BaseUtil.getLabel(CN.THROUGH_SHOULIJIAN_TUPO,UIConfig.UI_ORANGE);
         this._tuPoLabel.adjustContent = false;
         this._tuPoLabel.width = 268;
         this._tuPoLabel.setPosition(this._nameField.x,_loc5_.y + 2);
         addChild(this._tuPoLabel);
         this._tuPoNameField = BaseUtil.getFormItem(CN.SHOULIJIAN_PANEL_JIAN_NAME,[65280,16777215],[74,78]);
         this._tuPoNameField.x = this._nameField.x;
         this._tuPoNameField.y = this._tuPoLabel.y + this._tuPoLabel.height;
         addChild(this._tuPoNameField);
         this._toPoPingjiField = BaseUtil.getFormItem(CN.SHOULIJIAN_PANEL_PIN_JIE,[65280,16777215],[74,40]);
         this._toPoPingjiField.x = this._tuPoNameField.x + this._tuPoNameField.width + 2;
         this._toPoPingjiField.y = this._tuPoNameField.y;
         addChild(this._toPoPingjiField);
         this._tuPoBtn = BaseUtil.getButton(CN.THROUGH_SHOULIJIAN_KAISHI_TUPOPINGJING,this.toPoHandler);
         this._tuPoBtn.isScale9Grid = false;
         this._tuPoBtn.width = UIConfig.btn_width_six;
         this._tuPoBtn.x = _width - this._tuPoBtn.width - 20;
         this._tuPoBtn.y = _height - this._tuPoBtn.height - UIConfig.BORDER_GAP;
         addChild(this._tuPoBtn);
         this._tuPoBtn.isDelay = true;
         this._gouMaiBtn = BaseUtil.getButton(CN.THROUGH_SHOULIJIAN_BUY_ITME,this.gouMaiHandler);
         this._gouMaiBtn.x = 20;
         this._gouMaiBtn.y = this._tuPoBtn.y;
         addChild(this._gouMaiBtn);
         this._failCheckBox = new MCheckBoxF();
         this._failCheckBox.isScale9Grid = false;
         this._failCheckBox.width = 118;
         this._failCheckBox.text = CN.PETLAYERTAB_CHENCK_BOX_NAME_2;
         this._failCheckBox.downTextColor = this._failCheckBox.overTextColor = this._failCheckBox.upTextColor;
         this._failCheckBox.x = this._tuPoBtn.x - this._failCheckBox.width - 10;
         this._failCheckBox.y = this._tuPoBtn.y + 2;
         this.addChild(this._failCheckBox);
         this._failCheckBox.addEventListener(MouseEvent.CLICK,this.continueToPoHandler,false,0,true);
         EventManager.addEventListener(EventManager.ITEM_DATAS_CHANGED,this.itemDataChangedHandler);
      }
      
      public function toPoResult(param1:int) : void
      {
         if(param1 == 1)
         {
            this.clearLayerTimeOut();
         }
         else if(this._failCheckBox.selected && param1 == 0)
         {
            this._callId = setTimeout(this.continueToPoShouLiJian,900);
         }
      }
      
      private function gouMaiHandler(param1:MouseEvent) : void
      {
         if(!this._itemData)
         {
            return;
         }
         var _loc2_:CashShopWindowEvent = new CashShopWindowEvent(CashShopWindowEvent.REQUEST_CASH_ITEM_INFO);
         _loc2_.id = this._itemData.id;
         EventManager.dispatchEvent(_loc2_);
      }
      
      private function continueToPoShouLiJian() : void
      {
         this.clearLayerTimeOut();
         this.toPoHandler(null);
      }
      
      public function clearLayerTimeOut() : void
      {
         clearTimeout(this._callId);
      }
      
      public function updateXingYunValue(param1:int) : void
      {
         if(Boolean(this._configure) && Boolean(this._configure.stageUp))
         {
            this._xinYunBar.setData(param1,this._configure.stageUp.zhufu_show);
         }
      }
      
      private function itemDataChangedHandler(param1:Event) : void
      {
         var _loc2_:Object = null;
         if(this._configure)
         {
            _loc2_ = this._configure.stageUp;
            if(_loc2_)
            {
               this._moneyField.contentText = BaseUtil.getConditionString(_loc2_.needMoney,API.dataCenter.cocoNuts);
               this._jingHuaField.contentText = BaseUtil.getConditionString(_loc2_.needZq,API.dataCenter.stats.zq);
               this._itemData = ItemFactory.createSingleItem(_loc2_.needItemId);
               this._itemField.contentText = this._itemData.name + BaseUtil.getConditionString(_loc2_.needItemCnt,API.dataCenter.isBagExistItem(this._itemData.id)) + "个";
               this._ratioBar.setData(_loc2_.prob,100);
            }
         }
         else
         {
            this._moneyField.contentText = "0";
            this._jingHuaField.contentText = "0";
            this._itemData = null;
            this._itemField.contentText = " ";
            this._ratioBar.setData(0,0);
            this._xinYunBar.setData(0,0);
         }
      }
      
      private function continueToPoHandler(param1:MouseEvent) : void
      {
         if(!this._failCheckBox.selected)
         {
            clearTimeout(this._callId);
         }
      }
   }
}

