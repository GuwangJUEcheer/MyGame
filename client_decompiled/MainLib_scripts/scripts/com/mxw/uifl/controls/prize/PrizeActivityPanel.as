package com.mxw.uifl.controls.prize
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtilUI;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MTextInput2;
   import com.mxw.uifl.base.controls.MUIComponent;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.controls.component.LeafBorder;
   import flash.display.DisplayObject;
   import flash.events.KeyboardEvent;
   import flash.events.MouseEvent;
   
   public class PrizeActivityPanel extends MUIComponent
   {
      
      private static const TOTAL_TYPE:String = "total";
      
      private static const EACH_TYPE:String = "each";
      
      private var _yuabBaoLabel:MGlowLabel;
      
      private var _path:String = "";
      
      private var _moneyInput:MTextInput2;
      
      private var _eachPrizeItems:Array = [];
      
      private var _prizeContent:LeafBorder;
      
      private var _configure:Object;
      
      private var _descTextArea:TextArea2;
      
      private var _prizeItems:Array = [];
      
      private var _activityLable:MGlowLabel;
      
      private var _prizeExContent:LeafBorder;
      
      private var _line1:DisplayObject;
      
      public function PrizeActivityPanel()
      {
         super();
      }
      
      private function showView() : void
      {
         var _loc4_:Object = null;
         var _loc5_:Object = null;
         var _loc6_:PrizeItem = null;
         if(!this._configure)
         {
            return;
         }
         this.hideView();
         if(Boolean(this._configure.info) && Boolean(this._configure.info.hasOwnProperty("desc")))
         {
            this._descTextArea.htmlText = this._configure.info.desc;
         }
         var _loc1_:Object = this._configure["actions"]["total"];
         var _loc2_:int = 0;
         var _loc3_:Number = this._prizeContent.y + 10;
         for each(_loc4_ in _loc1_)
         {
            _loc6_ = new PrizeItem(CN.replaceString(CN.PRIZE_ACTIVITY_PANEL_HUODONG_LEIJI_TIME,_loc4_["cash"]),_loc4_,PrizeActivityPanel.TOTAL_TYPE,_loc2_);
            _loc6_.x = this._prizeContent.x + UIConfig.CONTENT_GAP;
            _loc6_.y = _loc3_;
            _loc6_.prizeBtn.addEventListener(MouseEvent.CLICK,this.clickPrizeBtnHandler);
            addChild(_loc6_);
            this._prizeItems.push(_loc6_);
            _loc3_ += 75;
            _loc2_++;
         }
         this._prizeContent.height = _loc3_ + 5 - this._prizeContent.y;
         this._prizeExContent.y = _loc3_ + 25;
         _loc5_ = this._configure["actions"]["each"];
         _loc2_ = 0;
         _loc3_ = this._prizeExContent.y + 10;
         for each(_loc4_ in _loc5_)
         {
            _loc6_ = new PrizeItem(CN.replaceString(CN.PRIZE_ACTIVITY_PANEL_HUODONG_JIAN_CHONGZHI,_loc4_["cash"]),_loc4_,PrizeActivityPanel.EACH_TYPE,_loc2_,true);
            _loc6_.x = this._prizeExContent.x + UIConfig.CONTENT_GAP;
            _loc6_.y = _loc3_;
            _loc6_.prizeBtn.addEventListener(MouseEvent.CLICK,this.clickPrizeBtnHandler);
            addChild(_loc6_);
            this._eachPrizeItems.push(_loc6_);
            _loc3_ += 75;
            _loc2_++;
         }
         this._prizeExContent.height = _loc3_ + 5 - this._prizeExContent.y;
         this._descTextArea.y = _loc3_ + 5 + UIConfig.BORDER_GAP;
         this._line1.y = this._descTextArea.y + 26;
         _height = this._descTextArea.y + this._descTextArea.height + 4;
      }
      
      public function onCzHuodong_updateStatus(param1:Object) : void
      {
         var _loc6_:PrizeItem = null;
         if(!param1 || param1.hasOwnProperty("active") && param1.active == 0)
         {
            return;
         }
         if(param1.path != this._path || !this._configure)
         {
            this._path = param1.path;
            this._configure = ImgUtil.getImg(ImgType.CzHuodong,this._path);
            this.showView();
         }
         var _loc2_:String = this.formatActivityDate(param1.beginTime);
         var _loc3_:String = this.formatActivityDate(param1.endTime);
         this._activityLable.htmlText = "<font color=\'#00ff00\'>" + CN.PRIZE_ACTIVITY_PANEL_TIME + "<font color=\'#ffffff\'>（" + _loc2_ + "-" + _loc3_ + "）</font>" + CN.PRIZE_ACTIVITY_PANEL_LEIJI_CHONGZHI + "</font>";
         this._moneyInput.text = param1.chargeTotal + "";
         var _loc4_:int = int(this._prizeItems.length);
         var _loc5_:int = 0;
         while(_loc5_ < _loc4_)
         {
            _loc6_ = PrizeItem(this._prizeItems[_loc5_]);
            _loc6_.count = param1.statusTotal[_loc5_];
            if(param1.detailTotal[_loc5_].count > 0 && param1.detailTotal[_loc5_].curr >= param1.detailTotal[_loc5_].count)
            {
               _loc6_.prizeBtn.enabled = false;
               _loc6_.prizeBtn.text = CN.PRIZE_GETED;
            }
            else
            {
               _loc6_.prizeBtn.enabled = _loc6_.count > 0;
               _loc6_.prizeBtn.text = CN.PRIZE_GET_BTN;
            }
            _loc5_++;
         }
         _loc4_ = int(this._eachPrizeItems.length);
         _loc5_ = 0;
         while(_loc5_ < _loc4_)
         {
            _loc6_ = PrizeItem(this._eachPrizeItems[_loc5_]);
            if(param1.detailEach[_loc5_].count > 0 && param1.detailEach[_loc5_].curr >= param1.detailEach[_loc5_].count)
            {
               _loc6_.prizeBtn.enabled = false;
               _loc6_.prizeBtn.text = CN.PRIZE_GETED;
            }
            else
            {
               _loc6_.prizeBtn.enabled = param1.statusEach[_loc5_] != 0;
               _loc6_.prizeBtn.text = CN.PRIZE_GET_BTN;
            }
            _loc6_.countInput.text = param1.statusEach[_loc5_];
            _loc5_++;
         }
      }
      
      private function formatActivityDate(param1:Object) : String
      {
         var _loc2_:Date = null;
         var _loc3_:String = null;
         if(param1 is Date)
         {
            _loc2_ = param1 as Date;
            return _loc2_.fullYear + "." + (_loc2_.month < 9 ? "0" + (_loc2_.month + 1) : _loc2_.month + 1) + "." + _loc2_.date;
         }
         _loc3_ = String(param1);
         if(_loc3_.length >= 10)
         {
            return _loc3_.substr(0,10).split("-").join(".");
         }
         return _loc3_;
      }
      
      private function hideView() : void
      {
         var _loc4_:PrizeItem = null;
         var _loc1_:Array = this._prizeItems.concat(this._eachPrizeItems);
         var _loc2_:int = int(_loc1_.length);
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = _loc1_[_loc3_];
            _loc4_.prizeBtn.removeEventListener(MouseEvent.CLICK,this.clickPrizeBtnHandler);
            _loc4_.destroy();
            if(_loc4_.parent)
            {
               removeChild(_loc4_);
            }
            _loc3_++;
         }
         this._prizeItems = [];
         this._eachPrizeItems = [];
      }
      
      private function clickPrizeBtnHandler(param1:MouseEvent) : void
      {
         var _loc2_:PrizeItem = MButton3(param1.currentTarget).parent as PrizeItem;
         if(_loc2_.type == PrizeActivityPanel.TOTAL_TYPE && _loc2_.count <= 0)
         {
            API.ui.addNotice(CN.PRIZE_ACTIVITY_PANEL_NOTICE_1);
            return;
         }
         API.client.requestCzHuodong_gain(this._configure.info.id + "",_loc2_.type,_loc2_.gainId);
      }
      
      override protected function createChildren() : void
      {
         var _loc1_:DisplayObject = null;
         super.createChildren();
         setSize(436,590);
         this._activityLable = new MGlowLabel();
         this._activityLable.adjustContent = false;
         this._activityLable.width = 280;
         this._activityLable.align = "right";
         this._activityLable.setPosition(UIConfig.CONTENT_GAP,1);
         addChild(this._activityLable);
         this._moneyInput = new MTextInput2();
         addChild(this._moneyInput);
         this._moneyInput.enableInput = false;
         this._moneyInput.align = "center";
         this._moneyInput.y = this._activityLable.y;
         this._moneyInput.x = this._activityLable.x + this._activityLable.width;
         this._moneyInput.width = 60;
         this._yuabBaoLabel = new MGlowLabel();
         this._yuabBaoLabel.color = UIConfig.UI_GREEN;
         this._yuabBaoLabel.text = CN.COIN;
         this._yuabBaoLabel.y = this._activityLable.y;
         this._yuabBaoLabel.x = this._moneyInput.x + this._moneyInput.width;
         addChild(this._yuabBaoLabel);
         _loc1_ = new LineHPicF();
         _loc1_.width = _width - UIConfig.BORDER_GAP * 2;
         _loc1_.x = UIConfig.BORDER_GAP;
         _loc1_.y = this._activityLable.y + 24;
         addChild(_loc1_);
         this._prizeContent = new LeafBorder(30);
         this._prizeContent.labelText = LangUtilUI.get("UI_35");
         this._prizeContent.setPosition(_loc1_.x,_loc1_.y + 20);
         this._prizeContent.setSize(_loc1_.width,240);
         addChild(this._prizeContent);
         this._prizeExContent = new LeafBorder(30);
         this._prizeExContent.labelText = LangUtilUI.get("UI_18");
         this._prizeExContent.setPosition(_loc1_.x,this._prizeContent.y + this._prizeContent.height + 20);
         this._prizeExContent.setSize(_loc1_.width,95);
         addChild(this._prizeExContent);
         this._descTextArea = new TextArea2();
         this._descTextArea.hasGlow = true;
         this._descTextArea.paddingH = this._descTextArea.paddingV = 5;
         this._descTextArea.setSkin(MPane_background);
         this._descTextArea.width = _loc1_.width;
         this._descTextArea.adjustContent = true;
         this._descTextArea.setPosition(_loc1_.x,this._prizeExContent.y + this._prizeExContent.height + UIConfig.BORDER_GAP);
         addChild(this._descTextArea);
         this._line1 = new LineHPicF();
         this._line1.width = _loc1_.width;
         this._line1.x = UIConfig.BORDER_GAP;
         this._line1.y = this._descTextArea.y + 26;
         addChild(this._line1);
         addEventListener(KeyboardEvent.KEY_DOWN,this.keyDownHandler,false,1000,true);
      }
      
      private function keyDownHandler(param1:KeyboardEvent) : void
      {
         param1.stopImmediatePropagation();
         if(parent)
         {
            parent.dispatchEvent(param1);
         }
      }
   }
}

import com.mxw.common.API;
import com.mxw.common.data.items.ItemData;
import com.mxw.common.data.items.ItemFactory;
import com.mxw.common.gameCommon.language.CN;
import com.mxw.common.tools.LangUtil;
import com.mxw.common.tools.PicTool;
import com.mxw.common.ui.UIConfig;
import com.mxw.uifl.base.controls.MButton3;
import com.mxw.uifl.base.controls.MGlowLabel;
import com.mxw.uifl.base.controls.MTextInput2;
import com.mxw.uifl.base.controls.tips.MToolTipText;
import com.mxw.uifl.controls.component.SimpleItemCell;
import flash.display.Sprite;

class PrizeItem extends Sprite
{
   
   private var items:Array = [];
   
   public var gainId:int;
   
   public var count:int;
   
   private var _data:Object;
   
   public var prizeBtn:MButton3;
   
   private var _ciLabel:MGlowLabel;
   
   private var _label:MGlowLabel;
   
   public var type:String;
   
   public var countInput:MTextInput2;
   
   private var _countLable:MGlowLabel;
   
   public function PrizeItem(param1:String, param2:Object, param3:String, param4:int, param5:Boolean = false)
   {
      super();
      this.type = param3;
      this.gainId = param4;
      this._data = param2;
      this._label = new MGlowLabel();
      this._label.adjustContent = false;
      this._label.width = 413;
      this._label.htmlText = param1;
      addChild(this._label);
      this.prizeBtn = new MButtonF();
      this.prizeBtn.width = UIConfig.btn_width_four;
      this.prizeBtn.x = 330;
      this.prizeBtn.text = CN.PRIZE_GET_BTN;
      this.prizeBtn.enabled = false;
      if(param5)
      {
         this.prizeBtn.y = this._label.y + 26;
         this._countLable = new MGlowLabel();
         this._countLable.adjustContent = false;
         this._countLable.width = 80;
         this._countLable.align = "right";
         this._countLable.color = UIConfig.UI_GREEN;
         this._countLable.text = CN.PRIZE_ACTIVITY_PANEL_COUNT_LABEL;
         this._countLable.setPosition(this.prizeBtn.x - 54,this.prizeBtn.y + this.prizeBtn.height + 2);
         addChild(this._countLable);
         this.countInput = new MTextInput2();
         this.countInput.width = 36;
         this.countInput.align = "center";
         this.countInput.enableInput = false;
         this.countInput.setPosition(this._countLable.x + this._countLable.width,this._countLable.y + 1);
         addChild(this.countInput);
         this._ciLabel = new MGlowLabel();
         this._ciLabel.adjustContent = false;
         this._ciLabel.width = 30;
         this._ciLabel.color = UIConfig.UI_GREEN;
         this._ciLabel.text = LangUtil.get("EXCHANGE_SHOP_CELL_WINDOW_CI");
         this._ciLabel.setPosition(this.countInput.x + this.countInput.width,this._countLable.y);
         addChild(this._ciLabel);
      }
      else
      {
         this.prizeBtn.y = this._label.y + 32;
      }
      this.showView();
      addChild(this.prizeBtn);
   }
   
   private function showView() : void
   {
      var _loc4_:Object = null;
      var _loc5_:SimpleItemCell = null;
      var _loc6_:ItemData = null;
      var _loc7_:String = null;
      var _loc1_:Number = this._label.y + 26;
      var _loc2_:Number = 0;
      var _loc3_:Object = this._data.items;
      for each(_loc4_ in _loc3_)
      {
         _loc5_ = new SimpleItemCell(true);
         _loc5_.setPosition(_loc2_,_loc1_);
         _loc6_ = ItemFactory.createSingleItem(_loc4_.id);
         _loc6_.count = _loc4_.count;
         _loc6_.canTrade = _loc4_.bind == 0 ? true : false;
         if(_loc4_.bind == 2)
         {
            _loc7_ = "";
            if(_loc4_.cash > 0)
            {
               _loc7_ += CN.COIN + "：" + _loc4_.cash;
            }
            if(_loc4_.cashbind > 0)
            {
               if(_loc7_)
               {
                  _loc7_ += "<br/>";
               }
               _loc7_ += CN.DIANJUAN + _loc4_.cashbind;
            }
            if(_loc4_.meso > 0)
            {
               if(_loc7_)
               {
                  _loc7_ += "<br/>";
               }
               _loc7_ += CN.MONEY + _loc4_.meso;
            }
            _loc5_.setIcon(PicTool.getItemPic(_loc4_.id,PicTool.ICON));
            _loc5_.setToolTip(MToolTipText.createToolTip(API.stage,_loc5_,_loc7_));
         }
         else
         {
            _loc5_.itemData = _loc6_;
         }
         _loc5_.label = _loc4_.count + "";
         addChild(_loc5_);
         _loc2_ += _loc5_.width + UIConfig.BORDER_GAP;
         this.items.push(_loc5_);
      }
   }
   
   public function destroy() : void
   {
      var _loc1_:SimpleItemCell = null;
      while(this.items.length > 0)
      {
         _loc1_ = this.items.shift();
         _loc1_.destroy();
         removeChild(_loc1_);
      }
      while(numChildren > 0)
      {
         removeChildAt(0);
      }
      this.prizeBtn = null;
      this.countInput = null;
      this.items = null;
   }
}
