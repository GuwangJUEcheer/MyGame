package com.mxw.uifl.controls.familly
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.LangUtilUI;
   import com.mxw.common.tools.PicTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.flag.MapFlagInfo;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MTextInput2;
   import com.mxw.uifl.base.controls.MToolTip;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.controls.tips.MToolTipText;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.component.LeafBorder;
   import fl.controls.List;
   import fl.data.DataProvider;
   import fl.events.ListEvent;
   import flash.display.DisplayObject;
   import flash.display.GradientType;
   import flash.display.Graphics;
   import flash.display.Shape;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.geom.Matrix;
   import flash.geom.Point;
   
   public class FamillyFlagWindow extends UIWindow
   {
      
      private var _shiLiLabel:MLabel;
      
      private var _modifyFlagBloodBtn:MButton3;
      
      private var _data:Array;
      
      private var _countLabel:MLabel;
      
      private var _labelTemplate:String = "<font color=\'#00ff00\'>[zise]</font><font color=\'#ff9119\'>[lvse]</font><font color=\'#ffde19\'>[lanse]</font>";
      
      private var _flagImage:Sprite;
      
      private var _flagLevelInput:MTextInput2;
      
      private var _progress:Shape;
      
      private var _flagNameInPut:MTextInput2;
      
      private var _flagTip:MToolTip;
      
      private var _helpBtn:MButton3;
      
      private var _icon:DisplayObject;
      
      private var _flagBgShape:Shape;
      
      private var _flagCountInput:MTextInput2;
      
      private var _insertFlagBtn:MButton3;
      
      private var _flagMaxCount:MLabel;
      
      private var _list:List;
      
      public function FamillyFlagWindow()
      {
         super(620,370,true);
      }
      
      public function updateTooltip() : void
      {
         this.destroyTooltip();
         var _loc1_:String = LangUtil.get("FAMILLY_FLAG_WINDOW_INSERT_FLAG_TIP");
         var _loc2_:int = FamillyManager.getInstance().myFlagCount;
         if(_loc2_ < FamillyManager.MAX_INSERT_FLAGS)
         {
            _loc1_ = CN.replaceString(_loc1_,"<font color=\'#00ff00\'>" + _loc2_ + "/" + FamillyManager.MAX_INSERT_FLAGS + "</font>");
         }
         else
         {
            _loc1_ = CN.replaceString(_loc1_,"<font color=\'#ff0000\'>" + _loc2_ + "/" + FamillyManager.MAX_INSERT_FLAGS + "</font>");
         }
         this._flagTip = MToolTipText.createToolTip(API.stage,this._insertFlagBtn,_loc1_);
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         this.destroyTooltip();
         super.onCloseBtnClick(param1);
      }
      
      private function drawProgress() : void
      {
         var _loc16_:MapFlagInfo = null;
         var _loc17_:int = 0;
         var _loc18_:int = 0;
         var _loc19_:Object = null;
         var _loc1_:Array = [];
         var _loc2_:Array = FamillyManager.getInstance().flagList;
         var _loc3_:int = int(this._data.length);
         var _loc4_:int = _loc2_ ? int(_loc2_.length) : 0;
         var _loc5_:int = 0;
         while(_loc5_ < _loc4_)
         {
            _loc16_ = _loc2_[_loc5_];
            _loc17_ = int(_loc1_.length);
            _loc18_ = 0;
            while(_loc18_ < _loc17_)
            {
               if(_loc1_[_loc18_].famillyInfo.bang_id == _loc16_.bang_id)
               {
                  ++_loc1_[_loc18_].count;
                  break;
               }
               _loc18_++;
            }
            if(_loc18_ == _loc17_)
            {
               _loc19_ = {
                  "count":1,
                  "famillyInfo":_loc16_
               };
               _loc1_.push(_loc19_);
            }
            _loc5_++;
         }
         _loc1_.sortOn("count",Array.NUMERIC | Array.DESCENDING);
         var _loc6_:int = _loc1_.length > 0 ? int(_loc1_[0].count) : 0;
         var _loc7_:int = _loc1_.length > 1 ? int(_loc1_[1].count) : 0;
         var _loc8_:int = _loc3_ - _loc6_ - _loc7_;
         var _loc9_:String = this._labelTemplate.replace("[zise]",_loc6_ > 0 ? "1:" + _loc1_[0].famillyInfo.bangName + "(" + _loc6_ + CN.FAMILLY_FLAG_WINDOW_MIAN + ")" : " ");
         _loc9_ = _loc9_.replace("[lvse]",_loc7_ > 0 ? "2:" + _loc1_[1].famillyInfo.bangName + "(" + _loc7_ + CN.FAMILLY_FLAG_WINDOW_MIAN + ")" : " ");
         _loc9_ = _loc9_.replace("[lanse]",_loc8_ > 0 ? CN.FAMILLY_FLAG_WINDOW_OTHER + "(" + _loc8_ + CN.FAMILLY_FLAG_WINDOW_MIAN + ")" : " ");
         this._shiLiLabel.htmlText = _loc9_;
         this._countLabel.text = _loc3_ + CN.FAMILLY_FLAG_WINDOW_MIAN;
         this._flagMaxCount.text = CN.replaceString(CN.FAMILLY_FLAG_WINDOW_MAX_COUNT,_loc3_);
         var _loc10_:Matrix = new Matrix();
         var _loc11_:Graphics = this._progress.graphics;
         _loc11_.clear();
         if(_loc3_ == 0)
         {
            return;
         }
         var _loc12_:Number = 12;
         var _loc13_:Number = 364 * (_loc6_ / _loc3_);
         _loc11_.lineStyle(0,0,0,true);
         _loc10_.createGradientBox(_loc13_,_loc12_,Math.PI / 2);
         _loc11_.beginGradientFill(GradientType.LINEAR,[1596960,65280,1596960],[1,1,1],[0,90,255],_loc10_);
         _loc11_.drawRect(0,0,_loc13_,_loc12_);
         var _loc14_:Number = 364 * (_loc7_ / _loc3_);
         _loc10_.createGradientBox(_loc14_,_loc12_,Math.PI / 2,_loc13_,0);
         _loc11_.beginGradientFill(GradientType.LINEAR,[7225095,16748825,7225095],[1,1,1],[0,90,255],_loc10_);
         _loc11_.drawRect(_loc13_,0,_loc14_,_loc12_);
         var _loc15_:Number = 364 * (_loc8_ / _loc3_);
         _loc10_.createGradientBox(_loc15_,_loc12_,Math.PI / 2,_loc13_ + _loc14_);
         _loc11_.beginGradientFill(GradientType.LINEAR,[7759872,16768537,7759872],[1,1,1],[0,90,255],_loc10_);
         _loc11_.drawRect(_loc13_ + _loc14_,0,_loc15_,_loc12_);
         _loc11_.endFill();
         _loc17_ = int(_loc1_.length);
         _loc5_ = 0;
         while(_loc5_ < _loc17_)
         {
            if(_loc1_[_loc5_].famillyInfo.bang_id == FamillyManager.getInstance().myFamillyInfo.id)
            {
               this._flagCountInput.text = _loc1_[_loc5_].count + CN.FAMILLY_FLAG_WINDOW_MIAN;
               break;
            }
            _loc5_++;
         }
      }
      
      public function initView() : void
      {
         ProgressView.showProgress(this);
         this._list.dataProvider = new DataProvider([]);
      }
      
      private function modifyFlagBloodHandler(param1:MouseEvent) : void
      {
         if(this._list.selectedItem)
         {
            if(this._list.selectedItem.flag_hp < this._list.selectedItem.flag_maxhp)
            {
               FamillyPopUpWindow.popUpWindow(CN.FAMILLY_FLAG_WINDOW_XIUFU_FLAG,null,this.sureToModifyFlagBlood,CN.COMMON_OK);
            }
            else
            {
               API.ui.addNotice(CN.FAMILLY_FLAG_WINDOW_BU_XIUFU_FLAG);
            }
         }
         else
         {
            API.ui.addNotice(CN.FAMILLY_FLAG_WINDOW_SELECT_FLAG);
         }
      }
      
      private function createListLable(param1:String, param2:Point, param3:Number, param4:Boolean = true) : void
      {
         var _loc6_:DisplayObject = null;
         var _loc5_:MGlowLabel = new MGlowLabel();
         _loc5_.adjustContent = false;
         _loc5_.color = UIConfig.UI_ZHONG_SE;
         _loc5_.align = "center";
         _loc5_.setPosition(param2.x,param2.y - 2);
         _loc5_.setSize(param3,20);
         _loc5_.text = param1;
         addChild(_loc5_);
         if(param4)
         {
            _loc6_ = new TableSeparatorLineF();
            _loc6_.x = param2.x + param3;
            _loc6_.y = param2.y;
            addChild(_loc6_);
         }
      }
      
      override protected function createChildren() : void
      {
         var _loc2_:MLabel = null;
         var _loc7_:DisplayObject = null;
         var _loc9_:DisplayObject = null;
         var _loc10_:DisplayObject = null;
         super.createChildren();
         title = CN.FAMILLY_FLAG_WINDOW_TITLE;
         var _loc1_:LeafBorder = new LeafBorder(12);
         _loc1_.labelText = LangUtilUI.get("UI_6");
         _loc1_.width = 150;
         _loc1_.height = _contentBg.height - 20 - UIConfig.BORDER_GAP;
         _loc1_.x = _contentBg.x + UIConfig.BORDER_GAP;
         _loc1_.y = _contentBg.y + 20;
         addChild(_loc1_);
         _loc2_ = BaseUtil.getLabel(CN.FAMILLY_FLAG_WINDOW_NAME);
         _loc2_.adjustContent = false;
         _loc2_.width = 130;
         _loc2_.setPosition(_loc1_.x + UIConfig.CONTENT_GAP,_loc1_.y + UIConfig.BORDER_GAP);
         addChild(_loc2_);
         this._flagNameInPut = BaseUtil.getTextInput2(UIConfig.UI_GREEN);
         this._flagNameInPut.enableInput = false;
         this._flagNameInPut.setPosition(_loc2_.x,_loc2_.y + 20);
         addChild(this._flagNameInPut);
         var _loc3_:MLabel = BaseUtil.getLabel(CN.FAMILLY_FLAG_WINDOW_LEVEL);
         _loc3_.adjustContent = false;
         _loc3_.width = 130;
         _loc3_.setPosition(_loc2_.x,this._flagNameInPut.y + this._flagNameInPut.height);
         addChild(_loc3_);
         this._flagLevelInput = BaseUtil.getTextInput2(UIConfig.UI_GREEN);
         this._flagLevelInput.setPosition(_loc2_.x,_loc3_.y + 20);
         this._flagLevelInput.enableInput = false;
         addChild(this._flagLevelInput);
         this._flagImage = new Sprite();
         this._flagImage.x = _loc2_.x;
         this._flagImage.y = this._flagLevelInput.y + this._flagLevelInput.height + 2;
         var _loc4_:DisplayObject = new MPane_background();
         _loc4_.width = _loc4_.height = 120;
         this._flagImage.addChild(_loc4_);
         addChild(this._flagImage);
         var _loc5_:MLabel = BaseUtil.getLabel(CN.FAMILLY_FLAG_WINDOW_COUNT);
         _loc5_.adjustContent = false;
         _loc5_.width = 130;
         _loc5_.setPosition(_loc2_.x,this._flagImage.y + this._flagImage.height + 2);
         addChild(_loc5_);
         this._flagCountInput = BaseUtil.getTextInput2(UIConfig.UI_GREEN);
         this._flagCountInput.setPosition(_loc2_.x,_loc5_.y + 20);
         this._flagCountInput.enableInput = false;
         addChild(this._flagCountInput);
         this._flagCountInput.text = CN.FAMILLY_FLAG_COUNT_INPUT;
         this._flagMaxCount = BaseUtil.getLabel(CN.FAMILLY_FLAG_MAX_COUNT);
         this._flagMaxCount.adjustContent = false;
         this._flagMaxCount.width = 130;
         this._flagMaxCount.setPosition(_loc2_.x,this._flagCountInput.y + this._flagCountInput.height);
         addChild(this._flagMaxCount);
         var _loc6_:LeafBorder = new LeafBorder(30);
         _loc6_.labelText = LangUtilUI.get("UI_54");
         _loc6_.x = _loc1_.x + _loc1_.width + 1;
         _loc6_.y = _loc1_.y;
         _loc6_.width = _contentBg.x + _contentBg.width - _loc6_.x - UIConfig.BORDER_GAP;
         _loc6_.height = 60;
         addChild(_loc6_);
         _loc7_ = BaseUtil.getLabel2(LangUtilUI.get("UI_73"),56);
         _loc7_.x = _loc6_.x + UIConfig.BORDER_GAP + 2;
         _loc7_.y = _loc6_.y + 10;
         addChild(_loc7_);
         var _loc8_:DisplayObject = new LineHPicF();
         _loc8_.x = _loc6_.x + 3;
         _loc8_.y = _loc7_.y + 18;
         _loc8_.width = _loc6_.width - 6;
         addChild(_loc8_);
         _loc9_ = new TableSeparatorLineF();
         _loc9_.x = _loc7_.x + 50 + 3;
         _loc9_.y = _loc8_.y + _loc8_.height + 4;
         addChild(_loc9_);
         this._shiLiLabel = BaseUtil.getLabel("");
         this._shiLiLabel.adjustContent = false;
         this._shiLiLabel.align = "center";
         this._shiLiLabel.width = 370;
         this._shiLiLabel.setPosition(_loc9_.x + 4,_loc7_.y - 6);
         addChild(this._shiLiLabel);
         this._countLabel = BaseUtil.getLabel("");
         this._countLabel.adjustContent = false;
         this._countLabel.width = 50;
         this._countLabel.align = "center";
         this._countLabel.setPosition(_loc6_.x + 3,_loc8_.y + 3);
         addChild(this._countLabel);
         _loc10_ = new MTextInput_background();
         _loc10_.width = 372;
         _loc10_.height = 20;
         _loc10_.x = _loc9_.x + 4;
         _loc10_.y = _loc8_.y + 6;
         addChild(_loc10_);
         this._progress = new Shape();
         this._progress.x = _loc10_.x + 4;
         this._progress.y = _loc10_.y + 4;
         addChild(this._progress);
         var _loc11_:LeafBorder = new LeafBorder(30);
         _loc11_.labelText = LangUtilUI.get("UI_72");
         _loc11_.x = _loc6_.x;
         _loc11_.y = _loc6_.y + _loc6_.height + 20;
         _loc11_.width = _loc6_.width;
         _loc11_.height = _contentBg.y + _contentBg.height - _loc11_.y - UIConfig.BORDER_GAP;
         addChild(_loc11_);
         this._list = new List();
         this._list.x = _loc11_.x + UIConfig.BORDER_GAP;
         this._list.y = _loc11_.y + 27;
         this._list.doubleClickEnabled = true;
         this._list.rowHeight = 23;
         this._list.width = _loc11_.width - UIConfig.BORDER_GAP * 2 - 2;
         this._list.height = _loc11_.height - 32;
         addChild(this._list);
         this._list.setStyle("cellRenderer",FamillyFlagItemRenderer);
         this._list.addEventListener(Event.CHANGE,this.listChangedHandler,false,0,true);
         this._list.addEventListener(ListEvent.ITEM_DOUBLE_CLICK,this.listItemDoubledHandler,false,0,true);
         var _loc12_:Point = new Point();
         _loc12_.x = this._list.x;
         _loc12_.y = _loc11_.y + UIConfig.BORDER_GAP + 2;
         var _loc13_:Number = 80;
         this.createListLable(CN.LABEL_STRINGS[0],_loc12_,_loc13_);
         _loc12_.x += _loc13_;
         _loc13_ = 50;
         this.createListLable(CN.LABEL_STRINGS[1],_loc12_,_loc13_);
         _loc12_.x += _loc13_;
         _loc13_ = 80;
         this.createListLable(CN.LABEL_STRINGS[2],_loc12_,_loc13_);
         _loc12_.x += _loc13_;
         _loc13_ = 40;
         this.createListLable(CN.LABEL_STRINGS[3],_loc12_,_loc13_);
         _loc12_.x += _loc13_;
         _loc13_ = 80;
         this.createListLable(CN.LABEL_STRINGS[4],_loc12_,_loc13_);
         _loc12_.x += _loc13_;
         _loc13_ = 90;
         this.createListLable(CN.LABEL_STRINGS[5],_loc12_,_loc13_,false);
         var _loc14_:DisplayObject = new LineHPicF();
         _loc14_.width = this._list.width;
         _loc14_.x = this._list.x;
         _loc14_.y = _loc12_.y + 18;
         addChild(_loc14_);
         this._helpBtn = BaseUtil.getButton(CN.FAMILLY_FLAG_WINDOW_HELP,this.showHelpView);
         this._insertFlagBtn = BaseUtil.getButton(CN.FAMILLY_FLAG_WINDOW_INSERT_FLAG,this.insertFlagHandler);
         this._modifyFlagBloodBtn = BaseUtil.getButton(CN.FAMILLY_FLAG_WINDOW_MODIFY_FLAG,this.modifyFlagBloodHandler);
         this._modifyFlagBloodBtn.visible = false;
         this._insertFlagBtn.isDelay = this._modifyFlagBloodBtn.isDelay = true;
         var _loc15_:String = CN.FAMILLY_FLAG_WINDOW_BLOOD_TIP;
         MToolTipText.createToolTip(API.stage,this._modifyFlagBloodBtn,_loc15_);
         addChild(this._helpBtn);
         addChild(this._insertFlagBtn);
         addChild(this._modifyFlagBloodBtn);
         this._helpBtn.x = (_width - this._helpBtn.width - this._insertFlagBtn.width - 60) / 2;
         this._modifyFlagBloodBtn.y = this._insertFlagBtn.y = this._helpBtn.y = _height - this._helpBtn.height - UIConfig.BORDER_GAP;
         this._insertFlagBtn.x = this._helpBtn.x + this._helpBtn.width + 30;
         this._modifyFlagBloodBtn.x = this._insertFlagBtn.x + this._insertFlagBtn.width + 30;
         this.updateTooltip();
      }
      
      private function insertFlagHandler(param1:MouseEvent) : void
      {
         if(this._list.selectedItem)
         {
            if(FamillyManager.getInstance().myFlagCount < FamillyManager.MAX_INSERT_FLAGS)
            {
               FamillyPopUpWindow.popUpWindow(CN.FAMILLY_FLAG_WINDOW_XIAOHAO_JINBI,null,this.sureToInsertFlag,CN.COMMON_OK);
            }
            else
            {
               API.ui.addNotice(LangUtil.get("FAMILLY_FLAG_INSERT_FINISHED"));
            }
         }
         else
         {
            API.ui.addNotice(CN.FAMILLY_FLAG_WINDOW_SELECT_MAP);
         }
      }
      
      private function updateButtonState(param1:int) : void
      {
         var _loc2_:Boolean = false;
         var _loc3_:int = 0;
         if(FamillyManager.getInstance().isManager)
         {
            _loc2_ = FamillyManager.getInstance().isInWarMaps(param1);
            _loc3_ = FamillyManager.getInstance().getMapFlagFamillyId(param1);
            this._insertFlagBtn.enabled = _loc2_ && _loc3_ == 0;
            this._modifyFlagBloodBtn.enabled = _loc2_ && _loc3_ == FamillyManager.getInstance().myFamillyInfo.id;
         }
         else
         {
            this._insertFlagBtn.enabled = this._modifyFlagBloodBtn.enabled = false;
         }
      }
      
      private function sureToInsertFlag(param1:Object) : void
      {
         API.client.requestAddMapFlag(this._list.selectedItem.map_id);
      }
      
      private function destroyTooltip() : void
      {
         if(this._flagTip)
         {
            this._flagTip.removeTip();
            this._flagTip = null;
         }
      }
      
      private function showHelpView(param1:MouseEvent) : void
      {
         FamillyManager.getInstance().showWindow(UIConfig.FAMILLY_FLAG_HELP_WINDOW);
      }
      
      private function sureToModifyFlagBlood(param1:Object) : void
      {
         API.client.requestCureMapFlag(this._list.selectedItem.map_id);
      }
      
      private function listChangedHandler(param1:Event) : void
      {
         if(this._list.selectedItem)
         {
            this.updateButtonState(this._list.selectedItem.map_id);
         }
      }
      
      private function listItemDoubledHandler(param1:ListEvent) : void
      {
         API.ui.qusetClickText(1,param1.item.map_id);
      }
      
      public function setData(param1:Array) : void
      {
         ProgressView.hideProgress(this);
         this._data = this.getFlags(param1);
         var _loc2_:int = this._list.selectedIndex;
         if(this._list.dataProvider)
         {
            this._list.dataProvider.removeAll();
            this._list.dataProvider.concat(this._data);
            EventManager.dispatchEvent(new Event(EventManager.Flag_DATAS_CHANGED));
         }
         else
         {
            this._list.dataProvider = new DataProvider(this._data);
         }
         this.drawProgress();
         this._flagNameInPut.text = FamillyManager.getInstance().myFamillyInfo.name;
         this._flagLevelInput.text = FamillyManager.getInstance().myFamillyInfo.level + "";
         if(Boolean(this._icon) && Boolean(this._icon.parent))
         {
            this._icon.parent.removeChild(this._icon);
         }
         if(this._flagBgShape && Boolean(this._flagBgShape.parent))
         {
            this._flagBgShape.parent.removeChild(this._flagBgShape);
         }
         this._flagBgShape = new Shape();
         this._flagBgShape.graphics.clear();
         this._flagBgShape.graphics.beginFill(this.getJiaHuiLevelColor(FamillyManager.getInstance().myFamillyInfo.level));
         this._flagBgShape.graphics.drawRect(0,0,this._flagImage.width,this._flagImage.height);
         this._flagBgShape.graphics.endFill();
         this._flagImage.addChildAt(this._flagBgShape,1);
         this._icon = PicTool.getJiaHuiPic(FamillyManager.getInstance().myFamillyInfo.flagStyle);
         this._icon.x = (this._flagImage.width - this._icon.width) / 2;
         this._icon.y = (this._flagImage.height - this._icon.height) / 2;
         this._flagImage.addChild(this._icon);
         if(_loc2_ == -1)
         {
            _loc2_ = 0;
         }
         this._list.selectedIndex = _loc2_;
         this.listChangedHandler(null);
      }
      
      private function getJiaHuiLevelColor(param1:int) : uint
      {
         switch(param1)
         {
            case 1:
               return 16777215;
            case 2:
               return 65280;
            case 3:
               return 2003199;
            case 4:
               return 12190201;
            default:
               return 16766720;
         }
      }
      
      private function getFlags(param1:Array) : Array
      {
         var _loc4_:Object = null;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:MapFlagInfo = null;
         var _loc2_:Array = new Array();
         var _loc3_:Object = FamillyManager.getInstance().getFamillyWarMaps();
         for each(_loc4_ in _loc3_)
         {
            _loc5_ = param1 ? int(param1.length) : 0;
            _loc6_ = 0;
            while(_loc6_ < _loc5_)
            {
               if(_loc4_.mapid == param1[_loc6_].map_id)
               {
                  _loc2_.push(param1[_loc6_]);
                  break;
               }
               _loc6_++;
            }
            if(_loc6_ == _loc5_)
            {
               _loc7_ = new MapFlagInfo();
               _loc7_.map_id = _loc4_.mapid;
               _loc7_.x = _loc4_.x;
               _loc7_.y = _loc4_.y;
               _loc2_.push(_loc7_);
            }
         }
         return _loc2_;
      }
   }
}

