package com.mxw.uifl.controls.prize
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.PicTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MTextInput2;
   import com.mxw.uifl.base.controls.MUIComponent;
   import com.mxw.uifl.base.controls.ProgramButton;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.controls.tips.MToolTipText;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.component.LeafBorder;
   import com.mxw.uifl.controls.component.SimpleItemCell;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   
   public class PrizeFirstCZWindow extends MUIComponent
   {
      
      private var _yuabBaoLabel:MGlowLabel;
      
      private var _cellPanel:Sprite;
      
      private var _moneyInput:MTextInput2;
      
      private var _lingQuBtn:MButton3;
      
      private var _line:DisplayObject;
      
      private var _configure:Object;
      
      private var _descField:TextArea2;
      
      private var _prizeContent:LeafBorder;
      
      private var _scCell:SimpleItemCell;
      
      private var _czBtn:ProgramButton;
      
      private var _activityLable:MGlowLabel;
      
      public function PrizeFirstCZWindow()
      {
         super();
      }
      
      public function update() : void
      {
         var _loc1_:Number = NaN;
         var _loc2_:Number = NaN;
         var _loc3_:Object = null;
         var _loc4_:Object = null;
         var _loc5_:SimpleItemCell = null;
         var _loc6_:ItemData = null;
         var _loc7_:String = null;
         if(!this._configure)
         {
            this._configure = ImgUtil.getImg(ImgType.CzHuodong,"fc");
            if(!this._configure)
            {
               return;
            }
            this._descField.htmlText = this._configure.info.desc;
            this._scCell.itemData = ItemFactory.createSingleItem(this._configure.info.libaoId);
            _loc1_ = 0;
            _loc2_ = 0;
            _loc3_ = ObjectAccessor.getFromObject(this._configure,["actions","each","0","items"]);
            for each(_loc4_ in _loc3_)
            {
               _loc5_ = new SimpleItemCell(true);
               _loc5_.setPosition(_loc1_,_loc2_);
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
               this._cellPanel.addChild(_loc5_);
               if(_loc1_ > (_loc5_.width + UIConfig.BORDER_GAP) * 7)
               {
                  _loc1_ = 0;
                  _loc2_ += _loc5_.height + UIConfig.BORDER_GAP;
               }
               else
               {
                  _loc1_ += _loc5_.width + UIConfig.BORDER_GAP;
               }
            }
         }
         this.updateStatus();
      }
      
      private function updateLayout() : void
      {
         this._descField.setPosition(this._cellPanel.x,this._cellPanel.y + this._cellPanel.height + UIConfig.BORDER_GAP);
         this._lingQuBtn.y = this._descField.y + this._descField.height + 10;
         this._lingQuBtn.x = (_width - this._lingQuBtn.width) / 2;
         var _loc1_:Number = this._lingQuBtn.y + this._lingQuBtn.height + 10;
         if(_loc1_ > 310)
         {
            height = _loc1_;
            this._line.width = _width - UIConfig.BORDER_GAP * 2 - 20;
            this._prizeContent.setSize(this._line.width,_loc1_ - this._prizeContent.y);
            this._czBtn.x = _width - this._czBtn.width - 44;
         }
         else
         {
            this._line.width = _width - UIConfig.BORDER_GAP * 2;
            this._prizeContent.setSize(this._line.width,_height - this._prizeContent.y + 8);
            this._czBtn.x = _width - this._czBtn.width - 24;
         }
      }
      
      override protected function createChildren() : void
      {
         super.createChildren();
         setSize(458,310);
         this._activityLable = new MGlowLabel();
         this._activityLable.adjustContent = false;
         this._activityLable.color = UIConfig.UI_GREEN;
         this._activityLable.width = 83;
         this._activityLable.align = "right";
         this._activityLable.setPosition(UIConfig.CONTENT_GAP,1);
         this._activityLable.text = LangUtil.get("PRIZE_SC_LEIJICHONGZHI");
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
         this._yuabBaoLabel.text = LangUtil.get("COIN");
         addChild(this._yuabBaoLabel);
         this._line = new LineHPicF();
         this._line.width = _width - UIConfig.BORDER_GAP * 2;
         this._line.x = UIConfig.BORDER_GAP;
         this._line.y = this._activityLable.y + 24;
         addChild(this._line);
         this._prizeContent = new LeafBorder(30);
         this._prizeContent.labelText = LangUtil.get("PRIZE_SC_JIANGLI");
         this._prizeContent.setPosition(this._line.x,this._line.y + 20);
         this._prizeContent.setSize(this._line.width,_height - this._prizeContent.y + 8);
         addChild(this._prizeContent);
         var _loc1_:MLabel = new MGlowLabel();
         _loc1_.color = UIConfig.UI_YELLOW;
         _loc1_.setPosition(this._prizeContent.x + UIConfig.CONTENT_GAP,this._prizeContent.y + 20);
         _loc1_.text = LangUtil.get("PRIZE_SC_TITTLE");
         addChild(_loc1_);
         this._scCell = new SimpleItemCell();
         this._scCell.setPosition(_loc1_.x,_loc1_.y + 20);
         addChild(this._scCell);
         var _loc2_:MGlowLabel = new MGlowLabel();
         _loc2_.color = UIConfig.UI_GREEN;
         _loc2_.setPosition(this._scCell.x + this._scCell.width + UIConfig.BORDER_GAP,this._scCell.y + 20);
         _loc2_.adjustContent = false;
         _loc2_.width = 340;
         _loc2_.text = LangUtil.get("PRIZE_SC_LABEL");
         addChild(_loc2_);
         this._czBtn = new ProgramButton();
         this._czBtn.style = {"upSkin":BaseUtil.getLocalPath() + CN.CHONG_ZHI_BUTTON_UPSKIN};
         this._czBtn.x = _width - this._czBtn.width - 24;
         this._czBtn.y = this._scCell.y;
         addChild(this._czBtn);
         this._czBtn.addEventListener(MouseEvent.CLICK,this.onClickCZ,false,0,true);
         this._czBtn.visible = Config.ENABLE_CZ == "1" ? true : false;
         this._cellPanel = new Sprite();
         this._cellPanel.x = this._scCell.x;
         this._cellPanel.y = this._scCell.y + this._scCell.height + UIConfig.CONTENT_GAP;
         addChild(this._cellPanel);
         this._descField = new TextArea2(UIConfig.UI_BLUE);
         this._descField.adjustContent = true;
         this._descField.width = this._line.width - 20;
         this._descField.height = 20;
         addChild(this._descField);
         this._lingQuBtn = new MButtonF();
         this._lingQuBtn.isScale9Grid = true;
         this._lingQuBtn.text = LangUtil.get("PRIZE_GET_BTN");
         addChild(this._lingQuBtn);
         this._lingQuBtn.addEventListener(MouseEvent.CLICK,this.lingQuHandler);
         this.updateLayout();
      }
      
      public function onClickCZ(param1:MouseEvent) : void
      {
         Config.WentToParamUrl(Config.ChargeUrl,"_blank");
      }
      
      public function updateStatus() : void
      {
         var _loc1_:Object = API.dataCenter.firstCZData;
         if(_loc1_)
         {
            this._moneyInput.text = _loc1_.chargeTotal + "";
            if(_loc1_.active == 0)
            {
               this._lingQuBtn.text = LangUtil.get("PRIZE_GET_BTN");
               this._lingQuBtn.enabled = true;
            }
            else
            {
               this._lingQuBtn.text = LangUtil.get("PRIZE_GETED");
               this._lingQuBtn.enabled = false;
            }
         }
         this.updateLayout();
      }
      
      private function lingQuHandler(param1:MouseEvent) : void
      {
         var _loc2_:Object = API.dataCenter.firstCZData;
         if(Boolean(_loc2_) && _loc2_.active == 0)
         {
            if(_loc2_.chargeTotal > 0)
            {
               API.client.requestCzHuodong_gainFC();
            }
            else
            {
               API.ui.addNotice(LangUtil.get("PRIZE_SC_PROMPT"));
            }
         }
      }
   }
}

