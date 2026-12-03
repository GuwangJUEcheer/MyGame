package com.mxw.uifl.controls.activityoldplayer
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
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MTextInput2;
   import com.mxw.uifl.base.controls.MUIComponent;
   import com.mxw.uifl.base.controls.ProgramButton;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.component.LeafBorder;
   import com.mxw.uifl.controls.component.SimpleItemCell;
   import com.mxw.uifl.controls.equip.ItemCaiLiaoBox;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   
   public class ChongZhiHaoLiPane extends MUIComponent
   {
      
      private var _yuabBaoLabel:MGlowLabel;
      
      private var _cellPanel:Sprite;
      
      private var _moneyInput:MTextInput2;
      
      private var _lingQuBtn:MButton3;
      
      private var _line:DisplayObject;
      
      private var _avtivityID:int;
      
      private var _currTotalMoney:int;
      
      private var _configure:Object;
      
      private var _descField:TextArea2;
      
      private var _prizeContent:LeafBorder;
      
      private var _scCell:ItemCaiLiaoBox;
      
      private var _czBtn:ProgramButton;
      
      private var _activityLable:MGlowLabel;
      
      private var _totalMoney:int;
      
      private var _oldPlayerManger:OldPlayerActivityManager = OldPlayerActivityManager.getInstance();
      
      public function ChongZhiHaoLiPane()
      {
         super();
      }
      
      public function updateInfo() : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         if(this._oldPlayerManger.currDay > this._oldPlayerManger.activityEndDay)
         {
            return;
         }
         var _loc1_:Object = this._oldPlayerManger._data;
         if(_loc1_)
         {
            this._avtivityID = _loc1_["huodongId"];
            this._moneyInput.text = _loc1_["chargeTotal"] + "";
            this._currTotalMoney = _loc1_["chargeTotal"] as int;
            _loc2_ = int(_loc1_["detailTotal"]["0"]["curr"]);
            _loc3_ = int(_loc1_["detailTotal"]["0"]["count"]);
            if(_loc2_ < _loc3_ || _loc3_ == 0 && _loc2_ == 0)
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
      }
      
      private function onClickCZ(param1:MouseEvent) : void
      {
         Config.WentToParamUrl(Config.ChargeUrl,"_blank");
      }
      
      private function showInfoPane() : void
      {
         var _loc1_:int = 0;
         var _loc2_:ItemData = null;
         var _loc3_:Object = null;
         var _loc4_:Number = NaN;
         var _loc5_:Number = NaN;
         var _loc6_:Object = null;
         var _loc7_:Object = null;
         var _loc8_:SimpleItemCell = null;
         if(!this._configure)
         {
            this._configure = ImgUtil.getImg(ImgType.CzHuodong,"wildcard");
            if(!this._configure)
            {
               return;
            }
            this._totalMoney = this._configure["actions"]["total"]["0"]["cash"] as int;
            this._descField.htmlText = this._configure["info"]["desc"] as String;
            _loc1_ = this._configure["actions"]["total"]["0"]["items"]["0"]["id"] as int;
            _loc2_ = ItemFactory.createSingleItem(_loc1_);
            _loc2_.canTrade = false;
            this._scCell.itemCell.itemData = _loc2_;
            this._scCell.label.text = StringTool.getItemString(_loc1_);
            _loc3_ = ImgUtil.getImg(ImgType.LiBao,_loc1_);
            if(!_loc3_)
            {
               return;
            }
            _loc4_ = 0;
            _loc5_ = 0;
            _loc6_ = ObjectAccessor.getFromObject(_loc3_,["spec","params","items","0"]);
            for each(_loc7_ in _loc6_)
            {
               _loc8_ = new SimpleItemCell(true);
               _loc8_.setPosition(_loc4_,_loc5_);
               _loc2_ = ItemFactory.createSingleItem(_loc7_.id);
               _loc2_.count = _loc7_.count;
               _loc2_.canTrade = _loc7_.bind == 0 ? true : false;
               _loc8_.itemData = _loc2_;
               _loc8_.label = _loc7_.count + "";
               this._cellPanel.addChild(_loc8_);
               if(_loc4_ > (_loc8_.width + UIConfig.BORDER_GAP) * 7)
               {
                  _loc4_ = 0;
                  _loc5_ += _loc8_.height + UIConfig.BORDER_GAP;
               }
               else
               {
                  _loc4_ += _loc8_.width + UIConfig.BORDER_GAP;
               }
            }
            this._descField.setPosition(this._cellPanel.x,this._cellPanel.y + this._cellPanel.height);
         }
      }
      
      private function initUIPane() : void
      {
         this._activityLable = new MGlowLabel();
         this._activityLable.adjustContent = false;
         this._activityLable.color = UIConfig.UI_GREEN;
         this._activityLable.width = 83;
         this._activityLable.align = "right";
         this._activityLable.setPosition(UIConfig.CONTENT_GAP,1);
         this._activityLable.text = LangUtil.get("PRIZE_SC_LEIJICHONGZHI");
         addChild(this._activityLable);
         this._moneyInput = new MTextInput2();
         this._moneyInput.enableInput = false;
         this._moneyInput.align = "center";
         this._moneyInput.y = this._activityLable.y;
         this._moneyInput.x = this._activityLable.x + this._activityLable.width;
         this._moneyInput.width = 60;
         this._moneyInput.text = "";
         addChild(this._moneyInput);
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
         this._prizeContent.labelText = LangUtil.get("OLDPLAYER_LEIJI_JIANGLI");
         this._prizeContent.setPosition(0,this._line.y + 20);
         this._prizeContent.setSize(414,280);
         addChild(this._prizeContent);
         this._scCell = new ItemCaiLiaoBox();
         this._scCell.width = 80;
         this._scCell.setPosition(this._prizeContent.x + UIConfig.CONTENT_GAP,this._prizeContent.y + 10);
         addChild(this._scCell);
         var _loc1_:MGlowLabel = new MGlowLabel();
         _loc1_.color = UIConfig.UI_GREEN;
         _loc1_.setPosition(this._prizeContent.x + 75,this._prizeContent.y + 52);
         _loc1_.adjustContent = false;
         _loc1_.width = 340;
         _loc1_.text = LangUtil.get("OLDPLAYER_PRIZE_LC_LABEL");
         addChild(_loc1_);
         this._czBtn = new ProgramButton();
         this._czBtn.style = {"upSkin":BaseUtil.getLocalPath() + CN.CHONG_ZHI_BUTTON_UPSKIN};
         this._czBtn.x = _width - this._czBtn.width - 24;
         this._czBtn.y = this._prizeContent.y + 30;
         addChild(this._czBtn);
         this._czBtn.addEventListener(MouseEvent.CLICK,this.onClickCZ,false,0,true);
         this._czBtn.visible = Config.ENABLE_CZ == "1" ? true : false;
         this._cellPanel = new Sprite();
         this._cellPanel.x = this._scCell.x;
         this._cellPanel.y = this._prizeContent.y + 75;
         addChild(this._cellPanel);
         this._descField = new TextArea2(UIConfig.UI_BLUE);
         this._descField.adjustContent = true;
         this._descField.width = this._line.width - 60;
         this._descField.height = 20;
         this._descField.htmlText = "";
         this._descField.setPosition(this._cellPanel.x,this._cellPanel.y + this._cellPanel.height);
         addChild(this._descField);
         this._lingQuBtn = new MButtonF();
         this._lingQuBtn.isScale9Grid = true;
         this._lingQuBtn.text = LangUtil.get("PRIZE_GET_BTN");
         this._lingQuBtn.x = 410 - 61;
         this._lingQuBtn.y = 295;
         addChild(this._lingQuBtn);
         this._lingQuBtn.addEventListener(MouseEvent.CLICK,this.lingQuHandler);
         this.showInfoPane();
         this.updateInfo();
      }
      
      private function lingQuHandler(param1:MouseEvent) : void
      {
         if(this._currTotalMoney < this._totalMoney)
         {
            API.ui.addNotice(LangUtil.get("OLDPLAYER_PRIZE_TISHI"));
         }
         else
         {
            this._oldPlayerManger.requestCzHuodong_gainWildcard(String(this._avtivityID),"total",0);
         }
      }
      
      override protected function createChildren() : void
      {
         setSize(415,300);
         this.initUIPane();
      }
   }
}

