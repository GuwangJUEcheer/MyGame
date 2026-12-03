package com.mxw.uifl.controls.ninja3v3
{
   import com.mxw.common.API;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MTextInput2;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFormat;
   
   public class Ninja3v3CreateTeamWindow extends UIWindow
   {
      
      private var _input:MTextInput2;
      
      public function Ninja3v3CreateTeamWindow()
      {
         super(450,225,true);
      }
      
      override protected function createChildren() : void
      {
         super.createChildren();
         title = "创建3v3小队";
         addChild(label("小队名称：",12,15258820,true,_contentBg.x + 35,_contentBg.y + 43,82));
         _input = new MTextInput2();
         _input.enableInput = true;
         _input.maxChars = 10;
         _input.align = "left";
         _input.setSize(250,24);
         _input.x = _contentBg.x + 120;
         _input.y = _contentBg.y + 40;
         addChild(_input);
         addChild(label("输入基础名称，系统会自动在末尾添加“战队”。",12,10066329,false,_contentBg.x + 55,_contentBg.y + 79,340,"center"));
         var confirm:MButton3 = BaseUtil.getButton("创建小队");
         confirm.width = 105;
         confirm.x = 116;
         confirm.y = 197;
         confirm.addEventListener(MouseEvent.CLICK,onConfirm,false,0,true);
         addChild(confirm);
         var cancel:MButton3 = BaseUtil.getButton("取消");
         cancel.width = 90;
         cancel.x = 245;
         cancel.y = 197;
         cancel.addEventListener(MouseEvent.CLICK,onCancel,false,0,true);
         addChild(cancel);
      }
      
      public function resetInput() : void
      {
         if(_input)
         {
            _input.text = "";
         }
      }
      
      private function onConfirm(param1:MouseEvent) : void
      {
         var name:String = _input && _input.text ? _input.text.replace(/^\s+|\s+$/g,"") : "";
         if(name.length < 2 || name.length > 10)
         {
            API.ui.addNotice("小队基础名称需要2至10个字符");
            return;
         }
         API.client.requestNinja3v3CreateTeam(name);
         closeSelf();
      }
      
      private function onCancel(param1:MouseEvent) : void
      {
         closeSelf();
      }
      
      private function closeSelf() : void
      {
         PopUpMananger.removeWindow(this);
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         closeSelf();
      }
      
      private function label(param1:String, param2:int, param3:uint, param4:Boolean, param5:Number, param6:Number, param7:Number, param8:String = "left") : TextField
      {
         var tf:TextField = new TextField();
         tf.x = param5;
         tf.y = param6;
         tf.width = param7;
         tf.height = 24;
         tf.mouseEnabled = false;
         tf.selectable = false;
         tf.defaultTextFormat = new TextFormat("_sans",param2,param3,param4,null,null,null,null,null,param8);
         tf.text = param1;
         return tf;
      }
   }
}

